import { IsString, MinLength, MaxLength } from 'class-validator';

export class CreateReportDto {
  @IsString()
  postId: string;

  @IsString()
  @MinLength(5)
  @MaxLength(500)
  reason: string;
}
