import { Injectable } from '@nestjs/common';
import {
  parkingSessionSelect,
  toParkingSessionResponse,
  type ParkingSessionResponse,
} from '../../common/parking-session-response';
import { PrismaService } from '../../prisma/prisma.service';
import { ListSessionsQueryDto } from './dto/list-sessions-query.dto';

@Injectable()
export class OverviewService {
  constructor(private readonly prisma: PrismaService) {}

  async listSessions(
    userId: string,
    query: ListSessionsQueryDto,
  ): Promise<ParkingSessionResponse[]> {
    const status = query.status ?? 'active';
    const orderBy =
      status === 'completed'
        ? [{ completedAt: 'desc' as const }, { startedAt: 'desc' as const }]
        : [{ startedAt: 'desc' as const }];

    const rows = await this.prisma.parkingSession.findMany({
      where: {
        userId,
        status,
      },
      select: parkingSessionSelect,
      orderBy,
    });

    return rows.map(toParkingSessionResponse);
  }
}
