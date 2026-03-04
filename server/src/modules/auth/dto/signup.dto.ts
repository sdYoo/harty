import { IsEmail, IsString, MinLength, MaxLength, IsArray, IsOptional } from 'class-validator';

export class SignupDto {
  @IsEmail()
  email: string;

  @IsString()
  @MinLength(6)
  @MaxLength(30)
  password: string;

  @IsString()
  @MinLength(2)
  @MaxLength(20)
  nickname: string;

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  topicIds?: string[];
}
