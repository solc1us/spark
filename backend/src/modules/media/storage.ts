import { Injectable } from '@nestjs/common';
import { pending } from '../../common/api-error';

type PhotoKind = 'vehicle' | 'landmark';

// Phase 2 supplies the local file implementation.
@Injectable()
export class PhotoStorage {
  async save(
    _file: Pick<Express.Multer.File, 'buffer' | 'mimetype'>,
    _kind: PhotoKind,
  ): Promise<{
    kind: PhotoKind;
    storageKey: string;
    mimeType: string;
  }> {
    return pending();
  }

  async read(_storageKey: string): Promise<Buffer> {
    return pending();
  }

  async remove(_storageKey: string): Promise<void> {
    return pending();
  }
}
