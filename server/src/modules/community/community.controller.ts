import {
  Controller,
  Get,
  Post,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
} from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { CommunityService } from './community.service';
import { CreateCommunityDto } from './dto/create-community.dto';
import { PaginationDto } from '../../common/dto/pagination.dto';
import { CurrentUser } from '../../common/decorators/current-user.decorator';

@Controller('communities')
export class CommunityController {
  constructor(private communityService: CommunityService) {}

  @Get()
  findAll(@Query() query: PaginationDto) {
    return this.communityService.findAll(query);
  }

  @Get('mine')
  @UseGuards(AuthGuard('jwt'))
  getMyCommunities(@CurrentUser('id') userId: string) {
    return this.communityService.getMyCommunitites(userId);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.communityService.findOne(id);
  }

  @Post()
  @UseGuards(AuthGuard('jwt'))
  create(@Body() dto: CreateCommunityDto) {
    return this.communityService.create(dto);
  }

  @Post(':id/join')
  @UseGuards(AuthGuard('jwt'))
  join(@Param('id') id: string, @CurrentUser('id') userId: string) {
    return this.communityService.join(id, userId);
  }

  @Delete(':id/leave')
  @UseGuards(AuthGuard('jwt'))
  leave(@Param('id') id: string, @CurrentUser('id') userId: string) {
    return this.communityService.leave(id, userId);
  }
}
