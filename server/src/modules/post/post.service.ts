import { Injectable, NotFoundException, ForbiddenException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { CreatePostDto } from './dto/create-post.dto';
import { FeedQueryDto } from './dto/feed-query.dto';

@Injectable()
export class PostService {
  constructor(private prisma: PrismaService) {}

  async create(authorId: string, dto: CreatePostDto) {
    // 커뮤니티 멤버 확인
    const membership = await this.prisma.communityMember.findUnique({
      where: {
        userId_communityId: {
          userId: authorId,
          communityId: dto.communityId,
        },
      },
    });

    if (!membership) {
      throw new ForbiddenException('커뮤니티에 가입한 후 글을 작성할 수 있습니다');
    }

    return this.prisma.post.create({
      data: {
        authorId,
        communityId: dto.communityId,
        content: dto.content,
        tags: dto.tags ?? [],
        imageUrls: dto.imageUrls ?? [],
        isAnonymous: dto.isAnonymous ?? false,
      },
      include: {
        author: { select: { id: true, nickname: true } },
        community: { select: { id: true, name: true } },
        _count: { select: { comments: true, reactions: true } },
      },
    });
  }

  async getFeed(userId: string, query: FeedQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const { communityId, tag, sort } = query;
    const skip = (page - 1) * limit;

    // 차단한 사용자 목록
    const blocks = await this.prisma.block.findMany({
      where: { blockerId: userId },
      select: { blockedId: true },
    });
    const blockedUserIds = blocks.map((b) => b.blockedId);

    // 내가 가입한 커뮤니티 필터
    const where: any = {
      status: 'ACTIVE',
      authorId: { notIn: blockedUserIds },
    };

    if (communityId) {
      where.communityId = communityId;
    } else {
      // communityId 미지정 시 내가 가입한 커뮤니티 피드
      const memberships = await this.prisma.communityMember.findMany({
        where: { userId },
        select: { communityId: true },
      });
      where.communityId = { in: memberships.map((m) => m.communityId) };
    }

    if (tag) {
      where.tags = { has: tag };
    }

    const orderBy =
      sort === 'popular'
        ? [{ reactions: { _count: 'desc' as const } }, { createdAt: 'desc' as const }]
        : [{ createdAt: 'desc' as const }];

    const [data, total] = await Promise.all([
      this.prisma.post.findMany({
        where,
        skip,
        take: limit,
        orderBy,
        include: {
          author: { select: { id: true, nickname: true } },
          community: { select: { id: true, name: true } },
          _count: { select: { comments: true, reactions: true } },
          reactions: {
            where: { userId },
            select: { type: true },
          },
        },
      }),
      this.prisma.post.count({ where }),
    ]);

    // 익명 게시물 처리
    const feed = data.map((post) => ({
      ...post,
      author: post.isAnonymous ? { id: null, nickname: '익명의 하티' } : post.author,
      myReactions: post.reactions.map((r) => r.type),
      reactions: undefined,
    }));

    return { data: feed, meta: { page, limit, total } };
  }

  async findOne(id: string, userId?: string) {
    const post = await this.prisma.post.findUnique({
      where: { id },
      include: {
        author: { select: { id: true, nickname: true } },
        community: { select: { id: true, name: true } },
        comments: {
          where: { parentId: null },
          include: {
            author: { select: { id: true, nickname: true } },
            replies: {
              include: {
                author: { select: { id: true, nickname: true } },
              },
              orderBy: { createdAt: 'asc' },
            },
          },
          orderBy: { createdAt: 'asc' },
        },
        _count: { select: { comments: true, reactions: true } },
      },
    });

    if (!post || post.status !== 'ACTIVE') {
      throw new NotFoundException('게시글을 찾을 수 없습니다');
    }

    return {
      ...post,
      author: post.isAnonymous ? { id: null, nickname: '익명의 하티' } : post.author,
    };
  }

  async delete(id: string, userId: string) {
    const post = await this.prisma.post.findUnique({ where: { id } });

    if (!post) {
      throw new NotFoundException('게시글을 찾을 수 없습니다');
    }
    if (post.authorId !== userId) {
      throw new ForbiddenException('본인의 게시글만 삭제할 수 있습니다');
    }

    return this.prisma.post.update({
      where: { id },
      data: { status: 'DELETED' },
    });
  }
}
