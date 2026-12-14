package jp.ac.shizuoka.bookorder;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.RequestParam;


@RestController
public class HelloController {

    @GetMapping("/hello")
    public String hello() {
        return "Hello from Spring Boot!";
    }

    @GetMapping("/echo")
    public String echo(
        @RequestParam(defaultValue = "") String keyword
    ) {
        return "受け取った文字列: " + keyword;
    }
}