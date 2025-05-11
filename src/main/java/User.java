/**
 * Das Interface repräsentiert die Benutzer,
 * die sich einloggen und Tasks erstellen/löschen können
 *
 * @author Justin, Hashim, Komeil
 * @version Mai 2025
 */
public interface User {

    /**
     * Erstellt ein Task für einen Benutzer
     */
    void createTask();

    /**
     * Löscht ein Task vom Benutzer
     *
     * @param task die Task, die gelöscht werden soll
     */
    void deleteTask(Task task);

    /**
     * Meldet den Benutzer im System an
     */
    void login();

    /**
     * Meldet den Benutzer vom System ab
     */
    void logout();
}
