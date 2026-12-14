package jp.ac.shizuoka.bookorder;

import java.util.List;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class StoreRepository {

    private final JdbcTemplate jdbcTemplate;

    public StoreRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<Store> findAll() {

        String sql = "SELECT id, name, stock, usage FROM stores";

        return jdbcTemplate.query(sql, (rs, rowNum) ->
            new Store(
                rs.getInt("id"),
                rs.getString("name"),
                rs.getString("stock"),
                rs.getString("usage")
            )
        );
    }
}