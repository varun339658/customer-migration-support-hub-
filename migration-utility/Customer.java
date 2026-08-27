/**
 * Customer - simple data model (Model in the ETL layer's own mini MVC-ish split)
 */
public class Customer {
    private String oldCrmId;
    private String name;
    private String email;
    private String phone;

    public Customer(String oldCrmId, String name, String email, String phone) {
        this.oldCrmId = oldCrmId;
        this.name = name;
        this.email = email;
        this.phone = phone;
    }

    public String getOldCrmId() { return oldCrmId; }
    public String getName() { return name; }
    public String getEmail() { return email; }
    public String getPhone() { return phone; }

    /** Escapes double quotes so this can be safely embedded in a JSON string. */
    private String esc(String s) {
        return s == null ? "" : s.replace("\"", "\\\"");
    }

    public String toJson(String batchId) {
        return String.format(
            "{\"oldCrmId\":\"%s\",\"name\":\"%s\",\"email\":\"%s\",\"phone\":\"%s\",\"source\":\"LegacyCRM\",\"batchId\":\"%s\"}",
            esc(oldCrmId), esc(name), esc(email), esc(phone), esc(batchId)
        );
    }

    @Override
    public String toString() {
        return oldCrmId + " | " + name + " | " + email + " | " + phone;
    }
}
