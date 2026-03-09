import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';

@Injectable()
export class RehabCenterService {
  constructor(private prisma: PrismaService) {}

  async findByRegion(region: string, type?: string) {
    const where: any = {
      region: { contains: region },
      isActive: true,
    };
    if (type) {
      where.type = type;
    }

    return this.prisma.rehabCenter.findMany({
      where,
      orderBy: { name: 'asc' },
    });
  }

  async findNearby(lat: number, lng: number, radiusKm = 3) {
    // 간단한 bounding box 방식 (추후 PostGIS 전환 가능)
    const latDelta = radiusKm / 111.32;
    const lngDelta = radiusKm / (111.32 * Math.cos((lat * Math.PI) / 180));

    return this.prisma.rehabCenter.findMany({
      where: {
        isActive: true,
        latitude: { gte: lat - latDelta, lte: lat + latDelta },
        longitude: { gte: lng - lngDelta, lte: lng + lngDelta },
      },
      orderBy: { name: 'asc' },
    });
  }

  async findOne(id: string) {
    return this.prisma.rehabCenter.findUnique({ where: { id } });
  }
}
