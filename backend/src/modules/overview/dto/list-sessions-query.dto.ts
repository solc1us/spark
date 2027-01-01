import { IsIn, IsOptional } from 'class-validator';

export class ListSessionsQueryDto {
  @IsOptional()
  @IsIn(['active', 'completed'])
  status?: 'active' | 'completed';
}
