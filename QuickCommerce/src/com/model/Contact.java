package com.model;

public class Contact {
    private long id;
    private String primaryContact;
    private String alternateContact;
    private String mainEmail;
    private String secondaryEmail;

    public Contact() {
    }

    public long getId() { return id; }
    public void setId(long id) { this.id = id; }

    public String getPrimaryContact() { return primaryContact; }
    public void setPrimaryContact(String primaryContact) { this.primaryContact = primaryContact; }

    public String getAlternateContact() { return alternateContact; }
    public void setAlternateContact(String alternateContact) { this.alternateContact = alternateContact; }

    public String getMainEmail() { return mainEmail; }
    public void setMainEmail(String mainEmail) { this.mainEmail = mainEmail; }

    public String getSecondaryEmail() { return secondaryEmail; }
    public void setSecondaryEmail(String secondaryEmail) { this.secondaryEmail = secondaryEmail; }
}