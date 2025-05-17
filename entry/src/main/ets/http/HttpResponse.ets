export class HttpResponse<T> {
  code?: number;
  message?: string;
  data?: T;
}

export class LoginResponse {
  token: string = '';
}

export class RegisterResponse {
  _password?: string;
  _email?: string;
  _username?: string;
}