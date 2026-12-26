package model;

import exception.WarlokException;
import java.sql.Timestamp;

/**
 * Abstract Class induk seluruh entitas domain dalam sistem WarLok PBO.
 * Memenuhi rubrik: Abstract Class, Inheritance, Enkapsulasi, & Polymorphism.
 */
public abstract class BaseEntity {

    protected int id;
    protected String nama;
    protected Timestamp createdAt;
    protected Timestamp updatedAt;

    public BaseEntity() {
    }

    public BaseEntity(int id, String nama) {
        this.id = id;
        this.nama = nama;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getNama() {
        return nama;
    }

    public void setNama(String nama) {
        this.nama = nama;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public Timestamp getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Timestamp updatedAt) {
        this.updatedAt = updatedAt;
    }

    public abstract String getRingkasan();

    public abstract void validasi() throws WarlokException;
}
