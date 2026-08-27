import java.util.regex.Pattern;

/**
 * CustomerValidator - single-responsibility class for validating
 * a Customer record before it is sent downstream. Kept separate
 * from Customer (data) and MigrationRunner (orchestration).
 */
public class CustomerValidator {

    private static final Pattern EMAIL_PATTERN =
        Pattern.compile("^[\\w.+-]+@[\\w-]+\\.[a-zA-Z]{2,}$");

    private static final Pattern PHONE_PATTERN =
        Pattern.compile("^\\d{10}$");

    public static ValidationResult validate(Customer c) {
        StringBuilder errors = new StringBuilder();

        if (c.getName() == null || c.getName().isBlank()) {
            errors.append("Name is required. ");
        }
        if (c.getEmail() == null || !EMAIL_PATTERN.matcher(c.getEmail()).matches()) {
            errors.append("Email is missing or invalid. ");
        }
        if (c.getPhone() != null && !c.getPhone().isBlank() && !PHONE_PATTERN.matcher(c.getPhone()).matches()) {
            errors.append("Phone must be 10 digits. ");
        }
        if (c.getOldCrmId() == null || c.getOldCrmId().isBlank()) {
            errors.append("Old CRM Id is required for dedupe. ");
        }

        boolean valid = errors.length() == 0;
        return new ValidationResult(valid, errors.toString().trim());
    }

    public static class ValidationResult {
        public final boolean valid;
        public final String message;

        public ValidationResult(boolean valid, String message) {
            this.valid = valid;
            this.message = message;
        }
    }
}
