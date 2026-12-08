/**
 * Domain Entity Student
 * Represents a student enrolled in Akademie Trutnov courses.
 */
export interface IStudentProps {
  id?: string;
  firstName: string;
  lastName: string;
  email: string;
  phone?: string | null;
  organization?: string | null;
  createdAt?: Date;
}

export class Student {
  public readonly id?: string;
  public readonly firstName: string;
  public readonly lastName: string;
  public readonly email: string;
  public readonly phone: string | null;
  public readonly organization: string | null;
  public readonly createdAt?: Date;

  constructor(props: IStudentProps) {
    this.id = props.id;
    this.firstName = props.firstName ? props.firstName.trim() : "";
    this.lastName = props.lastName ? props.lastName.trim() : "";
    this.email = props.email ? props.email.trim().toLowerCase() : "";
    this.phone = props.phone?.trim() || null;
    this.organization = props.organization ? props.organization.trim() : null;
    this.createdAt = props.createdAt;

    this.validate();
  }

  public get fullName(): string {
    return `${this.firstName} ${this.lastName}`.trim();
  }

  /**
   * Checks whether a provided phone number string has a valid format.
   * Empty, null, or undefined values are considered valid because phone is optional.
   */
  public static isValidPhone(phone?: string | null): boolean {
    if (phone === undefined || phone === null) return true;
    const trimmed = phone.trim();
    if (!trimmed) return true;
    if (trimmed.length > 30) return false;

    const allowedPattern = /^\+?(\(\d+\)|\d)[\d\s\-()]*\d$/;
    if (!allowedPattern.test(trimmed) || /\(\s*\)/.test(trimmed)) {
      return false;
    }

    let openParens = 0;
    for (const ch of trimmed) {
      if (ch === "(") openParens++;
      else if (ch === ")") {
        openParens--;
        if (openParens < 0) return false;
      }
    }
    if (openParens !== 0) return false;

    const digitsOnly = trimmed.replace(/\D/g, "");
    const minDigits = trimmed.startsWith("00") ? 11 : 9;
    const maxDigits = trimmed.startsWith("00") ? 17 : 15;
    return digitsOnly.length >= minDigits && digitsOnly.length <= maxDigits;
  }

  /**
   * Validates an optional phone number string and throws on invalid format.
   */
  public static validatePhone(phone?: string | null): void {
    if (!Student.isValidPhone(phone)) {
      throw new Error(
        "Invalid student phone number format. Expected 9 to 15 digits (e.g. +420 777 123 456)."
      );
    }
  }

  private validate(): void {
    if (!this.firstName || this.firstName.length < 2) {
      throw new Error("Student first name must have at least 2 characters.");
    }
    if (!this.lastName || this.lastName.length < 2) {
      throw new Error("Student last name must have at least 2 characters.");
    }
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!this.email || !emailRegex.test(this.email)) {
      throw new Error("Invalid student email address format.");
    }
    Student.validatePhone(this.phone);
  }
}
