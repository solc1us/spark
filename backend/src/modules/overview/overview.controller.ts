import { Controller, Get, Query, Req } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOkResponse,
  ApiQuery,
  ApiTags,
} from '@nestjs/swagger';
import { ApiError } from '../../common/api-error';
import type { ParkingSessionResponse } from '../../common/parking-session-response';
import type { AuthenticatedRequest } from '../auth/authenticated-request';
import { ListSessionsQueryDto } from './dto/list-sessions-query.dto';
import { OverviewService } from './overview.service';

@ApiTags('overview')
@ApiBearerAuth()
@Controller('sessions')
export class OverviewController {
  constructor(private readonly overviewService: OverviewService) {}

  @Get()
  @ApiOkResponse({ description: 'Daftar sesi parkir milik pengguna.' })
  @ApiQuery({
    name: 'status',
    required: false,
    enum: ['active', 'completed'],
  })
  async list(
    @Req() req: AuthenticatedRequest,
    @Query() query: ListSessionsQueryDto,
  ): Promise<{ data: ParkingSessionResponse[] }> {
    const userId = req.user?.id;
    if (!userId) {
      throw new ApiError(401, 'UNAUTHORIZED', 'Silakan masuk kembali.');
    }
    const data = await this.overviewService.listSessions(userId, query);
    return { data };
  }
}
