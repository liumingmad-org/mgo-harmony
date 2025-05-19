import util from '@ohos.util';


export interface JwtHeader {
  alg: string;
  typ?: string;
}

export interface JwtPayload {
  aud?: string;
  exp?: number;
  iat?: number;
  iss?: string;
  sub?: string;
  user_id?: string;
}

export interface JwtToken {
  header: JwtHeader,
  payload: JwtPayload,
  signature: string
}

export class JWTParser {
  /**
   * 解析 JWT，返回 { header, payload, signature }
   * {
   header: { alg: 'HS256' },
   payload: {
   aud: 'mgo_app',
   exp: 1779159456,
   iat: 1747623456,
   iss: 'ming',
   sub: 'auth',
   user_id: '22'
   },
   signature: '375MZ6ESMHTjGcMk2GbSFhqHBatVOnAzpF8iwigRUm8'
   }
   */


  static parse(token: string): JwtToken | null {
    if (!token || token.split('.').length !== 3) {
      console.error('无效的 JWT 格式');
      return null;
    }

    const parts = token.split('.');
    const headerB64 = parts[0];
    const payloadB64 = parts[1];
    const signature = parts[2];

    try {
      const headerJson = JWTParser.base64UrlDecode(headerB64);
      const payloadJson = JWTParser.base64UrlDecode(payloadB64);
      const header: JwtHeader = JSON.parse(headerJson);
      const payload: JwtPayload = JSON.parse(payloadJson);
      return { header, payload, signature };
    } catch (e) {
      console.error('解析 JWT 失败:', e);
    }
    return null;
  }

  /**
   * Base64URL 解码
   */
  private static base64UrlDecode(input: string): string {
    let base64 = input.replace(/-/g, '+').replace(/_/g, '/');
    const pad = 4 - (base64.length % 4);
    if (pad !== 4) {
      base64 += '='.repeat(pad);
    }
    const uint8 = new util.Base64Helper().decodeSync(base64);
    return new util.TextDecoder().decodeToString(uint8);
  }
}