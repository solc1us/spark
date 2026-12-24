import { plainToInstance, Transform } from 'class-transformer';
import {
  IsInt,
  IsNotEmpty,
  IsString,
  Max,
  Min,
  validateSync,
} from 'class-validator';

class Environment {
  @IsString()
  @IsNotEmpty()
  DATABASE_URL!: string;

  @IsString()
  @IsNotEmpty()
  HOST = '127.0.0.1';

  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? Number(value) : value,
  )
  @IsInt()
  @Min(1)
  @Max(65535)
  PORT = 3000;
}

export function validateEnvironment(
  input: Record<string, unknown>,
): Environment {
  const config = plainToInstance(Environment, input);
  const errors = validateSync(config);
  if (errors.length) {
    throw new Error(
      `Konfigurasi tidak valid: ${errors.map(({ property }) => property).join(', ')}`,
    );
  }
  return config;
}
