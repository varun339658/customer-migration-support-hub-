import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/**
 * MigrationRunner
 * Extract  : reads customers.csv (legacy CRM export)
 * Transform: validates + builds Customer objects (CustomerValidator)
 * Load     : POSTs each valid record to the Node.js integration service,
 *            which in turn calls the Salesforce REST endpoint.
 *
 * Usage: java MigrationRunner [path-to-csv] [integration-service-url]
 * Defaults: customers.csv, http://localhost:3000/api/migrate
 */
public class MigrationRunner {

    public static void main(String[] args) throws IOException, InterruptedException {
        String csvPath = args.length > 0 ? args[0] : "../sample-data/customers.csv";
        String endpoint = args.length > 1 ? args[1] : "http://localhost:3000/api/migrate";

        List<String> lines = Files.readAllLines(Paths.get(csvPath));
        if (lines.isEmpty()) {
            System.out.println("CSV is empty: " + csvPath);
            return;
        }

        String batchId = UUID.randomUUID().toString();
        System.out.println("Starting migration batch: " + batchId);

        HttpClient client = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();

        List<String> errorLog = new ArrayList<>();
        int successCount = 0;
        int failCount = 0;

        // Skip header row (index 0)
        for (int i = 1; i < lines.size(); i++) {
            String rawLine = lines.get(i);
            if (rawLine.isBlank()) continue;

            String[] parts = rawLine.split(",", -1);
            if (parts.length < 4) {
                errorLog.add("Row " + i + ": malformed CSV row -> " + rawLine);
                failCount++;
                continue;
            }

            Customer c = new Customer(parts[0].trim(), parts[1].trim(), parts[2].trim(), parts[3].trim());
            CustomerValidator.ValidationResult result = CustomerValidator.validate(c);

            if (!result.valid) {
                errorLog.add("Row " + i + " INVALID (" + result.message + "): " + c);
                failCount++;
                continue;
            }

            try {
                int statusCode = postToIntegrationService(client, endpoint, c.toJson(batchId));
                if (statusCode >= 200 && statusCode < 300) {
                    System.out.println("Row " + i + " -> sent OK (" + statusCode + "): " + c.getEmail());
                    successCount++;
                } else {
                    errorLog.add("Row " + i + " HTTP " + statusCode + " for " + c.getEmail());
                    failCount++;
                }
            } catch (IOException | InterruptedException e) {
                errorLog.add("Row " + i + " request failed: " + e.getMessage());
                failCount++;
            }
        }

        Files.write(Paths.get("errors.log"), errorLog);

        System.out.println("----------------------------------------");
        System.out.println("Batch " + batchId + " complete.");
        System.out.println("Success: " + successCount + " | Failed: " + failCount);
        System.out.println("Details for failures written to errors.log");
    }

    private static int postToIntegrationService(HttpClient client, String endpoint, String json)
            throws IOException, InterruptedException {
        HttpRequest request = HttpRequest.newBuilder()
            .uri(URI.create(endpoint))
            .header("Content-Type", "application/json")
            .timeout(Duration.ofSeconds(15))
            .POST(HttpRequest.BodyPublishers.ofString(json))
            .build();

        HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());
        return response.statusCode();
    }
}
