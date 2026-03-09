import { Controller, Get, Param, Query } from '@nestjs/common';
import { RehabCenterService } from './rehab-center.service';

@Controller('rehab-centers')
export class RehabCenterController {
  constructor(private service: RehabCenterService) {}

  @Get()
  find(
    @Query('region') region?: string,
    @Query('type') type?: string,
    @Query('lat') lat?: string,
    @Query('lng') lng?: string,
    @Query('radius') radius?: string,
  ) {
    if (lat && lng) {
      return this.service.findNearby(
        parseFloat(lat),
        parseFloat(lng),
        radius ? parseFloat(radius) : 3,
      );
    }
    return this.service.findByRegion(region ?? '도화동', type);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.service.findOne(id);
  }
}
