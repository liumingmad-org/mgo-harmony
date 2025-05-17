
export default class RingBuffer {
  private _buffer: Uint8Array;
  private _capacity: number = 0;
  private _head: number = 0;
  private _tail: number = 0;
  private _size: number = 0;

  constructor(capacity: number = 16 * 1024) {
    this._capacity = capacity;
    this._buffer = new Uint8Array(capacity);
  }

  size(): number {
    return this._size;
  }

  private freeSpace(): number {
    return this._capacity - this._size;
  }

  push(data: Uint8Array): number {
    if (data.byteLength > this.freeSpace()) {
      return 0;
    }

    for (let i=0; i<data.byteLength; i++) {
      let index = this._head+i;
      if (index >= this._capacity) {
        index -= this._capacity;
      }
      this._buffer[index] = data[i];
    }

    this._head += data.byteLength;
    if (this._head > this._capacity) {
      this._head -= this._capacity;
    }
    this._size += data.byteLength;
    return data.byteLength;
  }

  pop(size: number): number {
    if (size == 0 || this._size == 0) {
      return 0;
    }

    if (size > this._size) {
      size = this._size;
    }

    if (size >= this._size) {
      this._tail = this._head;
      this._size = 0;
    } else {
      this._tail += size;
      if (this._tail >= this._capacity) {
        this._tail -= this._capacity;
      }
      this._size -= size;
    }

    return size;
  }

  peek(index: number): number {
    let offset = this._tail + index;
    if (offset > this._capacity) {
      offset -= this._capacity;
    }
    return this._buffer[offset];
  }

  peekBulk(base: number = 0, len: number): Uint8Array {
    let res = new Uint8Array(len);
    for (let i=0; i<len; i++) {
      res[i] = this.peek(base+i);
    }
    return res;
  }


}