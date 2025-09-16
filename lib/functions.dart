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
// function that change the colors and the message from the state of temp
Map<String, dynamic> getTempStatus(double temp ,int ageMonth ) {
  String message;
  Color color;
switch(getAge(ageMonth)){
  case "Newborn":{
    if(temp<36){
      color=BabyCareColors.lowBlue;
      message="Low temperature, keep baby warm";
    }else if(temp<37.5){
      color=BabyCareColors.normalGreen;
      message="Normal temperature";
    }else if(temp<38){
      color=BabyCareColors.warningOrange;
      message="Slight fever, monitor closely";
    }else {
      color=BabyCareColors.dangerRed;
      message="Danger! See a doctor immediately";
    }
    break ;
  }
  case "Young Infant": {
    if(temp<36){
      color=BabyCareColors.lowBlue;
      message="Low temperature, keep baby warm";
    } else if(temp <37.5){
      color=BabyCareColors.normalGreen;
      message="Normal temperature";
    } else if(temp<38){
      color=BabyCareColors.warningOrange;
      message="Monitor (possibly due to teething)";
    } else if(temp<39){
      color=BabyCareColors.warningOrange;
      message="High fever, keep monitoring";
    } else{
      color=BabyCareColors.dangerRed;
      message="Danger! See a doctor immediately";
    }
    break;
  }
  case "Older Infant":{
    if(temp<36){
      color=BabyCareColors.lowBlue;
      message="Low temperature, keep baby warm";
    }else if(temp <37.5){
    color=BabyCareColors.normalGreen;
    message="Normal temperature";
    }else if(temp<39){
      color=BabyCareColors.warningOrange;
      message="High fever, keep monitoring";
    } else{
      color=BabyCareColors.dangerRed;
      message="Danger! See a doctor immediately";
    }
    break;
  }
  case "Toddler":{
    if(temp<36){
      color=BabyCareColors.lowBlue;
      message="Low temperature, keep baby warm";
    }else if(temp <37.5){
      color=BabyCareColors.normalGreen;
      message="Normal temperature";
    }else if(temp<39){
      color=BabyCareColors.warningOrange;
      message="High fever, keep monitoring";
    } else{
      color=BabyCareColors.dangerRed;
      message="Danger! See a doctor immediately";
    }
    break;
}
  default: {
    color = BabyCareColors.normalGreen;
    message = "Age group not defined";
    break;
  }

}
  return {"message": message, "color": color ,"temperature": temp};

}

