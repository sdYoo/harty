import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { CreateReactionDto } from './dto/create-reaction.dto';

@Injectable()
export class ReactionService {
  constructor(private prisma: PrismaService) {}

  async toggle(userId: string, dto: CreateReactionDto) {
    const existing = await this.prisma.reaction.findUnique({
      where: {
        userId_postId_type: {
          userId,
          postId: dto.postId,
          type: dto.type,
        },
      },
    });

    if (existing) {
      await this.prisma.reaction.delete({ where: { id: existing.id } });
      return { action: 'removed', type: dto.type };
    }

    await this.prisma.reaction.create({
      data: { userId, postId: dto.postId, type: dto.type },
    });

    return { action: 'added', type: dto.type };
  }

  async getPostReactionCounts(postId: string) {
    const counts = await this.prisma.reaction.groupBy({
      by: ['type'],
      where: { postId },
      _count: true,
    });

    return {
      HELPFUL: counts.find((c) => c.type === 'HELPFUL')?._count ?? 0,
      SUPPORT: counts.find((c) => c.type === 'SUPPORT')?._count ?? 0,
      SYMPATHY: counts.find((c) => c.type === 'SYMPATHY')?._count ?? 0,
    };
  }
}
