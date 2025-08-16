package com.example.miniproject.service;

import java.util.List;
import java.util.Optional;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;

import com.example.miniproject.entity.Scheme;
import com.example.miniproject.repository.SchemeRepository;

@Service
public class SchemeService {

    @Autowired
    private SchemeRepository schemeRepository;

    // Get all schemes
    public List<Scheme> getAllSchemes() {
        return schemeRepository.findAll();
    }

    // Get scheme by ID
    public Optional<Scheme> getSchemeById(Long id) {
        return schemeRepository.findById(id);
    }

    // Get schemes by department
    public List<Scheme> getSchemesByDepartment(String departmentName) {
        return schemeRepository.findByDepartmentNameIgnoreCase(departmentName);
    }

    // Get schemes by state
    public List<Scheme> getSchemesByState(String state) {
        return schemeRepository.findByStateIgnoreCase(state);
    }

    // Add a single scheme
    public Scheme addScheme(Scheme scheme) {
        return schemeRepository.save(scheme);
    }

    // Add multiple schemes
    public List<Scheme> addSchemesBulk(List<Scheme> schemes) {
        return schemeRepository.saveAll(schemes);
    }

    // Update scheme
    public Scheme updateScheme(Long id, Scheme updatedScheme) {
        return schemeRepository.findById(id).map(scheme -> {
            scheme.setSchemeName(updatedScheme.getSchemeName());
            scheme.setDepartmentName(updatedScheme.getDepartmentName());
            scheme.setState(updatedScheme.getState());
            scheme.setDescription(updatedScheme.getDescription());
            scheme.setEligibility(updatedScheme.getEligibility());
            scheme.setBenefits(updatedScheme.getBenefits());
            scheme.setWhereToApply(updatedScheme.getWhereToApply());
            scheme.setStatus(updatedScheme.getStatus());
            scheme.setRequiredDocuments(updatedScheme.getRequiredDocuments());
            return schemeRepository.save(scheme);
        }).orElseThrow(() -> new RuntimeException("Scheme not found with id " + id));
    }

    // Delete scheme
    public void deleteScheme(Long id) {
        schemeRepository.deleteById(id);
    }

	public ResponseEntity<List<Scheme>> updatebulk(List<Scheme> schemes) {
		List<Scheme> updatedSchemes = schemeRepository.saveAll(schemes);
        return ResponseEntity.ok(updatedSchemes);
	}

	
}
