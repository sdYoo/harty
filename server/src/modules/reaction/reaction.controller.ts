import { Controller, Post, Get, Body, Param, UseGuards } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { ReactionService } from './reaction.service';
import { CreateReactionDto } from './dto/create-reaction.dto';
import { CurrentUser } from '../../common/decorators/current-user.decorator';

@Controller('reactions')
@UseGuards(AuthGuard('jwt'))
export class ReactionController {
  constructor(private reactionService: ReactionService) {}

  @Post()
  toggle(@CurrentUser('id') userId: string, @Body() dto: CreateReactionDto) {
    return this.reactionService.toggle(userId, dto);
  }

  @Get('post/:postId')
  getPostReactions(@Param('postId') postId: string) {
    return this.reactionService.getPostReactionCounts(postId);
  }
}
