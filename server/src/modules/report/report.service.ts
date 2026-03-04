import { Injectable, ConflictException, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { CreateReportDto } from './dto/create-report.dto';

const AUTO_HIDE_THRESHOLD = 5;

@Injectable()
export class ReportService {
  constructor(private prisma: PrismaService) {}

  async create(reporterId: string, dto: CreateReportDto) {
    const post = await this.prisma.post.findUnique({
      where: { id: dto.postId },
    });

    if (!post || post.status !== 'ACTIVE') {
      throw new NotFoundException('게시글을 찾을 수 없습니다');
    }

    const existing = await this.prisma.report.findUnique({
      where: {
        reporterId_postId: { reporterId, postId: dto.postId },
      },
    });

    if (existing) {
      throw new ConflictException('이미 신고한 게시글입니다');
    }

    const report = await this.prisma.report.create({
      data: { reporterId, postId: dto.postId, reason: dto.reason },
    });

    // 신고 5회 누적 시 자동 숨김 (PRD 요구사항)
    const newCount = post.reportCount + 1;
    await this.prisma.post.update({
      where: { id: dto.postId },
      data: {
        reportCount: newCount,
        status: newCount >= AUTO_HIDE_THRESHOLD ? 'HIDDEN' : 'ACTIVE',
      },
    });

    return report;
  }
}
