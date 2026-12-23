// Yousef (Task 1) | Screens 2, 20–21 | Widgets pp. 12–13, 31–32 | Validate email, password length, phone and required fields. | Shared with Joanne

class Validators
{
  //Email validation
  static String? email(String? value)
  {
    if(value == null || value.trim().isEmpty)
    {
      return 'Please enter your email';
    }

    final emailPattern = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    );

    if(!emailPattern.hasMatch(value.trim()))
    {
      return 'Please enter a valid email address';
    }

    return null;
  }

  //Sign in password validation
  static String? password(String? value)
  {
    if(value == null || value.isEmpty)
    {
      return 'Please enter your password';
    }

    return null;
  }

  //Sign up password validation
  static String? newPassword(String? value)
  {
    if(value == null || value.isEmpty)
    {
      return 'Please enter your password';
    }

    if(value.length < 8)
    {
      return 'Password must be at least 8 characters';
    }

    return null;
  }

  //Full name validation
  static String? fullName(String? value)
  {
    if(value == null || value.trim().isEmpty)
    {
      return 'Please enter your full name';
    }

    if(value.trim().length < 3)
    {
      return 'Please enter a valid name';
    }

    return null;
  }

  //Jordanian mobile number validation
  static String? phone(String? value)
  {
    if(value == null || value.trim().isEmpty)
    {
      return 'Please enter your phone number';
    }

    final phonePattern = RegExp(
      r'^(?:\+962|0)?7[789][0-9]{7}$',
    );

    if(!phonePattern.hasMatch(value.trim()))
    {
      return 'Please enter a valid phone number';
    }

    return null;
  }

  //Required field validation
  static String? requiredField(String? value)
  {
    if(value == null || value.trim().isEmpty)
    {
      return 'This field is required';
    }

    return null;
  }
}