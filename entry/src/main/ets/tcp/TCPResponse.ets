export default class TCPResponse<T> {
  code: number = 0;
  message: string = '';
  data?: T;
}

export class SignInResponse {
  token: string = '';
}