package com.roudaina.babyCare.Mapper;


import com.roudaina.babyCare.DTO.Parent.ParentPasswordUpdateDTO;
import com.roudaina.babyCare.DTO.Parent.ParentResponseDTO;
import com.roudaina.babyCare.DTO.Parent.ParentRequestDTO;
import com.roudaina.babyCare.DTO.Parent.ParentUpdateDTO;
//import com.roudaina.babyCare.DTO.Parent.ParentPasswordUpdateDTO;
import com.roudaina.babyCare.entity.Parent;
import org.mapstruct.*;
import  org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;


@Mapper(
        componentModel = "spring",
        uses = {BabyMapper.class} //  لازم نربط Mapper الأطفال
)
public interface ParentMapper {

    // Convert ParentRequestDTO -> Parent Entity
    @Mapping(target = "id", ignore = true) // ID auto-generated
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
   // @Mapping(target = "babies", ignore = true)
    Parent toEntity(ParentRequestDTO dto);


    // Convert Parent Entity -> ParentResponseDTO
    @Mapping(target = "id", source = "id")
   // @Mapping(target = "babies", source = "babies")
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    @Mapping(target = "email", ignore = true)
    ParentResponseDTO toResponseDTO(Parent entity);

    // Update Parent from ParentUpdateDTO
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
  //  @Mapping(target = "babies", ignore = true)
    @Mapping(target = "password", ignore = true) // لتجنب مشاكل الـ password
    @Mapping(target = "email", ignore = true)
    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    void updateParentFromDto(ParentUpdateDTO dto, @MappingTarget Parent entity);

    // Update password from ParentPasswordUpdateDTO
    @Mapping(target = "email", ignore = true)// ما نبدلوش email
    @Mapping(target = "name", ignore = true)    // ما نبدلوش name
    @Mapping(target = "createdAt", ignore = true)
   // @Mapping(target = "babies", ignore = true)
    @Mapping(target = "password", ignore = true)
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    void updatePasswordFromDto(ParentPasswordUpdateDTO dto, @MappingTarget Parent parent);
}