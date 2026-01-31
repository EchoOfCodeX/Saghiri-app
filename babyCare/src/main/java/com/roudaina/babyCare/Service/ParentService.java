package com.roudaina.babyCare.Service;

import  com.roudaina.babyCare.DTO.Parent.ParentRequestDTO;
import com.roudaina.babyCare.DTO.Parent.ParentResponseDTO;
import com.roudaina.babyCare.DTO.Parent.ParentUpdateDTO;
import com.roudaina.babyCare.DTO.Parent.ParentPasswordUpdateDTO;
import com.roudaina.babyCare.Mapper.ParentMapper;
import com.roudaina.babyCare.entity.Parent;

import com.roudaina.babyCare.Mapper.ParentMapperImpl;
import com.roudaina.babyCare.Repository.ParentRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.context.config.ConfigDataResourceNotFoundException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.client.HttpStatusCodeException;

import java.lang.module.ResolutionException;
import java.util.List;
import java.util.stream.Collectors;


@Service
@RequiredArgsConstructor
public class ParentService {
    private final ParentRepository parentRepository;
    private final ParentMapper parentMapper;

    //انشاء parent جديد
    public ParentResponseDTO createParent(ParentRequestDTO dto){
        Parent parent = parentMapper.toEntity(dto);//تحويل من dto الى entity
        parentRepository.save(Parent);//حفظه في قاعدة البيانات
        return parentMapper.toResponseDTO(parent);//تحويل النتيجة الى dto

    }

    // جلب جميع parents
    public List<ParentResponseDTO> getAllParents() {
        return parentRepository.findAll()
                .stream()
                .map(ParentMapper::toResponseDTO)
                .collect(Collectors.toList());
    }

    //جلب parent حسب id
    public ParentResponseDTO getParentById(Long id){
        Parent parent=parentRepository.findById(id)
                .orElseThrow(() ->new ConfigDataResourceNotFoundException("Parent not found with ID: " + id));
        return parentMapper.toResponseDTO(parent);
    }

    //جلب parent حسب email
    public ParentResponseDTO getParentByEmail(String email) {
        Parent parent = parentRepository.findByEmail(email)
                .orElseThrow(() -> new ConfigDataResourceNotFoundException("Parent not found with email: " + email));
        return parentMapper.toResponseDTO(parent);
    }


    //تحديث بيانات ال parent
    public ParentResponseDTO updateParent(Long id ,ParentUpdateDTO dto){
        Parent existig =parentRepository.findById(id)
                .orElseThrow(() ->new ConfigDataResourceNotFoundException("Parent not found with Id : "+id));
        parentMapper.updateParentFromDto(dto,existig);
        parentRepository.save(existig);
        return parentMapper.toResponseDTO(existig);
    }



    //  تحديث كلمة المرور
    //هنا وقعت لي مشكلة مع setter and getter
    public void updateParentPassword(Long id, ParentPasswordUpdateDTO dto) {
        Parent existing = parentRepository.findById(id)
                .orElseThrow(() -> new ConfigDataResourceNotFoundException("Parent not found with ID: " + id));
        //التحقق من كلمة المرور القديمة قبل التحديث هنا ندخل oldPasswrd
        if(!
                existing.getPassword().equals(dto .getOldPassword())){
            throw new ResolutionException(HttpStatus.BAD_REQUEST,"old password is incorrect");
        }


        // هنا لتعين كلمة مرور جديدة
        existing.setPassword(dto.getNewPassword());

        // حفظالتغير في قاعدة البيانات
        parentRepository.save(existing);
    }


    // حذف Parent

    public void deleteParent(Long id) {
        if (!parentRepository.existsById(id)) {
            throw new ConfigDataResourceNotFoundException("Parent not found with ID: " + id);
        }
        parentRepository.deleteById(id);
    }


    //  البحث عن أولياء حسب الاسم

    public List<ParentResponseDTO> searchParentsByName(String name) {
        return parentRepository.findByNameContaining(name)
                .stream()
                .map(ParentMapper::toResponseDTO)
                .collect(Collectors.toList());
    }


}
