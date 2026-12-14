package jp.ac.shizuoka.bookorder;

public class Store {

    private int id;
    private String name;
    private String stock;
    private String usage;


public Store(int id, String name, String stock, String usage) {
    this.id = id;
    this.name = name;
    this.stock = stock;
    this.usage = usage;
}

public int getId() {
    return id;
}

public String getName() {
    return name;
}

public String getStock() {
    return stock;
}

public String getUsage() {
    return usage;
}
}
