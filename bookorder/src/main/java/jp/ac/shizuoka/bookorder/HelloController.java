package jp.ac.shizuoka.bookorder;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.RequestParam;
import java.util.List;
import java.util.ArrayList;


@RestController
public class HelloController {

    @GetMapping("/hello")
    public String hello() {
        return "Hello from Spring Boot!";
    }

    @GetMapping("/echo")
    public String echo(
        @RequestParam(name = "store-keyword", defaultValue = "") String keyword
    ) {
        List<String> stores = List.of("A店", "B店", "C店");

        List<String> results = new ArrayList<>();

        for (String store : stores) {
          if (store.contains(keyword)) {
              results.add(store);
          }
        }
        if (results.isEmpty()) {
           return "該当する店舗がありません";
       }
        return "受け取った文字列: " + keyword + " | 検索結果: " + String.join(", ", results);
    }

    /*@GetMapping("/search-stores")
    public List<String> searchStores(
        @RequestParam(name = "store-keyword", defaultValue = "") String keyword
    ) {
        List<String> stores = List.of("A店", "B店", "C店");

        List<String> results = new ArrayList<>();

        for (String store : stores) {
            if (store.contains(keyword)) {
                results.add(store);
            }
        }

        return results;
    }*/

    @GetMapping("/search-stores")
    public List<Store> searchStores(
        @RequestParam(name = "store-keyword", defaultValue = "") String keyword
    ) {
        List<Store> stores = List.of(
            new Store(1, "A店", "受取可能", "前回利用"),
            new Store(2, "B店", "受取可能", "以前に利用"),
            new Store(3, "C店", "受取可能", "自宅から近い店舗")
        );

        List<Store> results = new ArrayList<>();

        for (Store store : stores) {
            if (store.getName().contains(keyword)) {
                results.add(store);
            }
        }
        return results;
    }
}

