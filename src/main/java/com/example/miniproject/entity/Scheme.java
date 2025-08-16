package com.example.miniproject.entity;

import jakarta.persistence.AttributeConverter;
import jakarta.persistence.Column;
import jakarta.persistence.Convert;
import jakarta.persistence.Converter;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.util.List;
import java.util.Map;

/**
 * Scheme Entity with JSON converters in the same file
 */
@Entity
@Table(name = "schemes")
public class Scheme {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long schemeId;

    private String schemeName;
    private String departmentName;
    private String state;
    private String description;

    // Store eligibility as JSON object in DB (can contain strings, arrays, numbers, etc.)
    @Column(columnDefinition = "json")
    @Convert(converter = MapToJsonConverter.class)
    private Map<String, Object> eligibility;

    private String benefits;
    private String whereToApply;
    private String status; // Active / Inactive

    // Store documents as JSON array in DB
    @Column(columnDefinition = "json")
    @Convert(converter = ListToJsonConverter.class)
    private List<String> requiredDocuments;

    public Scheme() {}

    public Scheme(Long schemeId, String schemeName, String departmentName, String state, String description,
                  Map<String, Object> eligibility, String benefits, String whereToApply,
                  String status, List<String> requiredDocuments) {
        this.schemeId = schemeId;
        this.schemeName = schemeName;
        this.departmentName = departmentName;
        this.state = state;
        this.description = description;
        this.eligibility = eligibility;
        this.benefits = benefits;
        this.whereToApply = whereToApply;
        this.status = status;
        this.requiredDocuments = requiredDocuments;
    }

    // Getters & Setters
    public Long getSchemeId() { return schemeId; }
    public void setSchemeId(Long schemeId) { this.schemeId = schemeId; }

    public String getSchemeName() { return schemeName; }
    public void setSchemeName(String schemeName) { this.schemeName = schemeName; }

    public String getDepartmentName() { return departmentName; }
    public void setDepartmentName(String departmentName) { this.departmentName = departmentName; }

    public String getState() { return state; }
    public void setState(String state) { this.state = state; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Map<String, Object> getEligibility() { return eligibility; }
    public void setEligibility(Map<String, Object> eligibility) { this.eligibility = eligibility; }

    public String getBenefits() { return benefits; }
    public void setBenefits(String benefits) { this.benefits = benefits; }

    public String getWhereToApply() { return whereToApply; }
    public void setWhereToApply(String whereToApply) { this.whereToApply = whereToApply; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public List<String> getRequiredDocuments() { return requiredDocuments; }
    public void setRequiredDocuments(List<String> requiredDocuments) { this.requiredDocuments = requiredDocuments; }

    // ================= JSON CONVERTERS =================

    @Converter
    public static class MapToJsonConverter implements AttributeConverter<Map<String, Object>, String> {
        private static final ObjectMapper objectMapper = new ObjectMapper();

        @Override
        public String convertToDatabaseColumn(Map<String, Object> map) {
            try {
                return objectMapper.writeValueAsString(map);
            } catch (JsonProcessingException e) {
                throw new IllegalArgumentException("Error converting map to JSON", e);
            }
        }

        @Override
        public Map<String, Object> convertToEntityAttribute(String json) {
            try {
                return objectMapper.readValue(json, new TypeReference<Map<String, Object>>() {});
            } catch (Exception e) {
                throw new IllegalArgumentException("Error converting JSON to map", e);
            }
        }
    }

    @Converter
    public static class ListToJsonConverter implements AttributeConverter<List<String>, String> {
        private static final ObjectMapper objectMapper = new ObjectMapper();

        @Override
        public String convertToDatabaseColumn(List<String> list) {
            try {
                return objectMapper.writeValueAsString(list);
            } catch (JsonProcessingException e) {
                throw new IllegalArgumentException("Error converting list to JSON", e);
            }
        }

        @Override
        public List<String> convertToEntityAttribute(String json) {
            try {
                return objectMapper.readValue(json, new TypeReference<List<String>>() {});
            } catch (Exception e) {
                throw new IllegalArgumentException("Error converting JSON to list", e);
            }
        }
    }
}
