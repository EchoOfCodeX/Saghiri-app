import 'package:babycare/main.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
// function for age name
String getAge(int ageMonth) {
  if (ageMonth < 3) {
    return "Newborn";
  } else if (ageMonth < 6) {
    return "Young Infant";
  } else if (ageMonth < 12) {
    return "Older Infant";
  } else {
    return "Toddler";
  }
}


// function that change  the message from the state of temp
Map< String , dynamic > getTempStatus(double temp ,int ageMonth ) {
  String message;
switch(getAge(ageMonth)){
  case "Newborn":{
    if(temp<36){
      message= "Low temperature";
    }else if(temp<37.5){
      message="Normal temperature";
    }else if(temp<38){
      message="Slight fever";
    }else {
      message="Danger!";
    }
    break ;
  }
  case "Young Infant": {
    if(temp<36){
      message="Low temperature";
    } else if(temp <37.5){
      message="Normal temperature";
    } else if(temp<38){
      message="Monitor (possibly due to teething)";
    } else if(temp<39){
      message="High fever";
    } else{
      message="Danger!";
    }
    break;
  }
  case "Older Infant":{
    if(temp<36){
      message="Low temperature";
    }else if(temp <37.5){
    message="Normal temperature";
    }else if(temp<39){
      message="High fever";
    } else{
      message="Danger!";
    }
    break;
  }
  case "Toddler":{
    if(temp<36){
      message="Low temperature";
    }else if(temp <37.5){
      message="Normal temperature";
    }else if(temp<39){
      message="High fever";
    } else{
      message="Danger!";
    }
    break;
}
  default: {
    message = "Age group not defined";
    break;
  }
}
  return {"message": message ,"temperature": temp};
}
// function change the colors of message
Color getTempColor (String message){
  if(message =="Low temperature"){
    return (BabyCareColors.lowBlue);
  } else if(message =="Normal temperature"){
    return (BabyCareColors.normalGreen);
  } else if(message =="Slight fever" ||
      message =="Monitor (possibly due to teething)" ||
      message=="High fever"){
    return (BabyCareColors.warningOrange);
  }else if(message =="Danger!"){
    return (BabyCareColors.dangerRed);
  }
return (Colors.black26);
}

// function of heart beat message
Map< String , dynamic > getHeartStatus(double heartrate ,int ageMonth ){
  String? message;
  switch(getAge(ageMonth)) {
    case "Newborn":{
      if(heartBrate<80){
        message="";
      }
    }
    case "Young Infant":{

    }
    case "older Infant":{

    }
    case "toddler":{

    }
    default:

  } //I use  switch for cases of ages by mounth
}