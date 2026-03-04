import { IsString, IsIn } from 'class-validator';

export class CreateReactionDto {
  @IsString()
  postId: string;

  @IsIn(['HELPFUL', 'SUPPORT', 'SYMPATHY'])
  type: string;
}
