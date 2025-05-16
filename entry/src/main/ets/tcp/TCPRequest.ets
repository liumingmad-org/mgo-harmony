
export default class TCPRequest<T> {
  action?: string;
  data?: T;
}

export class SignInRequest {
  tcpToken?: string;
  token?: string;
}