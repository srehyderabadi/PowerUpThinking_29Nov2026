package com.demo.rustmagic;

import org.springframework.web.bind.annotation.*;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.List;
import java.util.Map;

@RestController
public class ItemController {

    public record Item(int id, String name, String category, double price) {}

    public record ComputeRequest(String input, Integer rounds) {}

    public record ComputeResponse(String digest, int rounds, int inputLength) {}

    private static final List<Item> ITEMS = List.of(
            new Item(1, "Gateway Proxy", "networking", 49.99),
            new Item(2, "Trace Collector", "observability", 89.50),
            new Item(3, "Chaos Injector", "resilience", 29.00),
            new Item(4, "SLO Evaluator", "monitoring", 59.75),
            new Item(5, "Policy Enforcer", "security", 74.25)
    );

    @GetMapping("/health")
    public Map<String, String> health() {
        return Map.of("status", "ok", "service", "rust-magic");
    }

    @GetMapping("/api/items")
    public List<Item> getItems() {
        return ITEMS;
    }

    @PostMapping("/api/compute")
    public ComputeResponse compute(@RequestBody(required = false) ComputeRequest req) throws NoSuchAlgorithmException {
        String input = (req != null && req.input() != null) ? req.input() : "rust-magic-demo";
        int rounds = (req != null && req.rounds() != null) ? Math.min(Math.max(req.rounds(), 1), 5000) : 500;

        MessageDigest md = MessageDigest.getInstance("SHA-256");
        byte[] hash = input.getBytes(StandardCharsets.UTF_8);
        for (int i = 0; i < rounds; i++) {
            hash = md.digest(hash);
        }

        StringBuilder hex = new StringBuilder(hash.length * 2);
        for (byte b : hash) {
            hex.append(String.format("%02x", b));
        }
        return new ComputeResponse(hex.toString(), rounds, input.length());
    }
}
