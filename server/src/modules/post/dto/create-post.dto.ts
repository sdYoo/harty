import {
  IsString,
  MinLength,
  MaxLength,
  IsArray,
  IsOptional,
  IsBoolean,
  ArrayMaxSize,
} from 'class-validator';

export class CreatePostDto {
  @IsString()
  communityId: string;

  @IsString()
  @MinLength(1)
  @MaxLength(5000)
  content: string;

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  tags?: string[];

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  @ArrayMaxSize(3)
  imageUrls?: string[];

  @IsOptional()
  @IsBoolean()
  isAnonymous?: boolean;
}
