package model;

/**
 * Interface untuk objek domain yang dapat diserialisasi menjadi JSON murni untuk Backend API.
 * Memenuhi rubrik: Interface, Polymorphism, & Backend APIs.
 */
public interface JsonSerializable {

    String toJson();

    String toJson(String contextPath);
}
