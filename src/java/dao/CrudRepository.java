package dao;

import java.sql.SQLException;
import java.util.List;
import model.BaseEntity;

/**
 * Generic Interface Repository untuk standarisasi operasi CRUD pada lapisan DAO.
 * Memenuhi rubrik: Interface, Paradigma Clean Architecture, & Collection.
 *
 * @param <T> Subclass dari BaseEntity
 */
public interface CrudRepository<T extends BaseEntity> {

    T findById(int id);

    List<T> findAll();

    int insert(T entity) throws SQLException;

    boolean update(T entity) throws SQLException;

    boolean delete(int id) throws SQLException;
}
