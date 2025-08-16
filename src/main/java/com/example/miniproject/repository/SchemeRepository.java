package com.example.miniproject.repository;

import com.example.miniproject.entity.Scheme;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface SchemeRepository extends JpaRepository<Scheme, Long> {

    List<Scheme> findByDepartmentNameIgnoreCase(String departmentName);
    
    List<Scheme> findByDepartmentNameAndState(String departmentName, String state);

    List<Scheme> findByStateIgnoreCase(String state);

    List<Scheme> findByStatusIgnoreCase(String status);
}
