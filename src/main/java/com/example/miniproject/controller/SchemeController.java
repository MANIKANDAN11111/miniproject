package com.example.miniproject.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.example.miniproject.entity.Scheme;
import com.example.miniproject.service.SchemeService;

@RestController
@RequestMapping("/api/schemes")
public class SchemeController {

    @Autowired
    private SchemeService schemeService;

    
    @GetMapping
    public List<Scheme> getAllSchemes(@RequestParam(required = false) String departmentName) {
        if(departmentName != null) {
            return schemeService.getSchemesByDepartment(departmentName);
        }
        return schemeService.getAllSchemes(); 
    }

    // Get scheme by ID
    @GetMapping("/{id}")
    public ResponseEntity<Scheme> getSchemeById(@PathVariable Long id) {
        return schemeService.getSchemeById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // Get schemes by department
    @GetMapping("/department/{departmentName}")
    public List<Scheme> getSchemesByDepartment(@PathVariable String departmentName) {
        return schemeService.getSchemesByDepartment(departmentName);
    }

    // Get schemes by state
    @GetMapping("/state/{state}")
    public List<Scheme> getSchemesByState(@PathVariable String state) {
        return schemeService.getSchemesByState(state);
    }

    // Add a single scheme
    @PostMapping
    public Scheme addScheme(@RequestBody Scheme scheme) {
        return schemeService.addScheme(scheme);
    }

    // Add multiple schemes (bulk)
    @PostMapping("/bulk")
    public List<Scheme> addSchemesBulk(@RequestBody List<Scheme> schemes) {
        return schemeService.addSchemesBulk(schemes);
    }
    
    @PutMapping("/bulk-update")
    public ResponseEntity<List<Scheme>> updateSchemes(@RequestBody List<Scheme> schemes) {
        return schemeService.updatebulk(schemes);
//        return ResponseEntity.ok(updatedSchemes);
    }

    // Update scheme
    @PutMapping("/{id}")
    public Scheme updateScheme(@PathVariable Long id, @RequestBody Scheme scheme) {
        return schemeService.updateScheme(id, scheme);
    }

    // Delete scheme
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteScheme(@PathVariable Long id) {
        schemeService.deleteScheme(id);
        return ResponseEntity.noContent().build();
    }
}
