export class HttpResponse<T> {
  code?: number;
  message?: string;
  data?: T;
}

export class LoginResponse {
  token: string = '';
}