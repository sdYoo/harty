import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { CreateCommunityDto } from './dto/create-community.dto';
import { PaginationDto } from '../../common/dto/pagination.dto';

@Injectable()
export class CommunityService {
  constructor(private prisma: PrismaService) {}

  async create(dto: CreateCommunityDto) {
    return this.prisma.community.create({
      data: {
        name: dto.name,
        description: dto.description,
        topicId: dto.topicId,
      },
      include: { topic: true, _count: { select: { members: true } } },
    });
  }

  async findAll(query: PaginationDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const skip = (page - 1) * limit;

    const [data, total] = await Promise.all([
      this.prisma.community.findMany({
        skip,
        take: limit,
        include: {
          topic: true,
          _count: { select: { members: true, posts: true } },
        },
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.community.count(),
    ]);

    return { data, meta: { page, limit, total } };
  }

  async findOne(id: string) {
    const community = await this.prisma.community.findUnique({
      where: { id },
      include: {
        topic: true,
        _count: { select: { members: true, posts: true } },
      },
    });

    if (!community) {
      throw new NotFoundException('커뮤니티를 찾을 수 없습니다');
    }

    return community;
  }

  async join(communityId: string, userId: string) {
    await this.findOne(communityId);

    return this.prisma.communityMember.upsert({
      where: {
        userId_communityId: { userId, communityId },
      },
      update: {},
      create: { userId, communityId },
    });
  }

  async leave(communityId: string, userId: string) {
    return this.prisma.communityMember.deleteMany({
      where: { userId, communityId },
    });
  }

  async getMyCommunitites(userId: string) {
    return this.prisma.community.findMany({
      where: { members: { some: { userId } } },
      include: {
        topic: true,
        _count: { select: { members: true, posts: true } },
      },
    });
  }
}
