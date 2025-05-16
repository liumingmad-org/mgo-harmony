import RingBuffer from "./RingBuffer";

export const HEADER_SIZE: number = 13;

export const MAGIC_NUMBER: string = "MOGO";

export const HEART_BEAT_INTERVAL: number = 5 * 1000;

export const COMMAND_HEART: number = 0;

export const COMMAND_AUTH: number = 1;

export const COMMAND_MOVE: number = 2;

export const COMMAND_QUERY: number = 3;

export const COMMAND_BUSSNESS: number = 4;

export const COMMAND_SERVER_PUSH: number = 5;

export class ProtocolHeader {
  // MOGO
  magic_number: ArrayBuffer = new ArrayBuffer(4);
  // 1
  version: number = 0;
  // JSON: 0
  serializationMethod: number = 0;
  // HEART:   0
  // AUTH:    1
  // MOVE:    2
  // QUERY:   3
  command: number = 0;
  // no
  serialNumber: number = 0;
  // 129
  dataLength: number = 0;
}

export class ProtocolParser {
  sunday_search(buf: RingBuffer, pattern: string): number {
    let n = buf.size();
    let m = pattern.length;
    if (m == 0) {
      return 0;
    }

    // 步长表
    let shift = new Map<string, number>();
    for (let i = 0; i < m; ++i) {
      shift.set(pattern[i], m - i);
    }

    let i = 0;
    while (i <= n - m) {
      let j = 0;
      while (j < m && buf.peek(i + j) == pattern[j].charCodeAt(0)) {
        ++j;
      }

      if (j == m) {
        return i;
      } // 匹配成功

      // 查看 i + m 位置的字符
      let next = i + m < n ? String.fromCharCode(buf.peek(i + m)) : '\0';
      i += shift.get(next) || m + 1;
    }

    return -1; // 匹配失败
  }

  // 检查并删除ringbuffer中无效的data
  clearInvalidData(buf: RingBuffer): void {
    let index = this.sunday_search(buf, MAGIC_NUMBER);
    if (index > 0) {
      buf.pop(index);
    }
  }

  // 检测ringbuffer里是否包含一个完整的协议, 如果存在，返回长度，不存在返回0
  existOneProtocol(buf: RingBuffer): number {
    if (buf.size() < HEADER_SIZE) {
      return 0;
    }

    // magic_number
    for (let i = 0; i < MAGIC_NUMBER.length; i++) {
      if (buf.peek(i) != (MAGIC_NUMBER[i].charCodeAt(0))) {
        return 0;
      }
    }

    // data_length
    let dataLen = (buf.peek(9) << 24) | (buf.peek(10) << 16) | (buf.peek(11) << 8) | buf.peek(12);
    let procLen = HEADER_SIZE + dataLen;
    if (procLen > buf.size()) {
      return 0;
    }

    return procLen;
  }

  parseHeader(buf: RingBuffer, len: number): ProtocolHeader | null {
    if (len < HEADER_SIZE) {
      return null;
    }

    // magic_number
    for (let i = 0; i < 4; i++) {
      if (buf.peek(i) != (MAGIC_NUMBER[i].charCodeAt(0))) {
        return null;
      }
    }

    let header = new ProtocolHeader();
    // version
    header.version = buf.peek(4);

    // serialization_method
    header.serializationMethod = buf.peek(5);

    // command
    header.command = buf.peek(6);

    // serial_number
    header.serialNumber = (buf.peek(7) << 8) | buf.peek(8);

    // data_length
    header.dataLength = (buf.peek(9) << 24) | (buf.peek(10) << 16) | (buf.peek(11) << 8) | buf.peek(12);

    return header;
  }
}