export const signUpLimitPerHour = 10;

export type SignUpBody = {
  email: string;
  password: string;
  username: string;
  is_adult: boolean;
  platform: "web" | "android";
  turnstile_token?: string;
};

export type SignUpFailure = {
  status: number;
  code: string;
};

export type CaptchaResult = "passed" | "failed" | "unavailable";

export interface SignUpServices {
  emailIsTaken(email: string): Promise<boolean>;
  usernameIsFree(username: string): Promise<boolean>;
  createAccount(
    body: SignUpBody,
  ): Promise<"created" | "email_taken" | "username_taken">;
  sendVerification(email: string): Promise<void>;
  checkCaptcha(token: string): Promise<CaptchaResult>;
  allowAttempt(address: string): Promise<boolean>;
}

const usernamePattern = /^[A-Za-z0-9][A-Za-z0-9_.]{4,19}$/;
const reserved = new Set(["admin", "hoppd"]);
const knownFields = new Set([
  "email",
  "password",
  "username",
  "is_adult",
  "platform",
  "turnstile_token",
]);

export function readBody(value: unknown): SignUpBody | SignUpFailure {
  if (value === null || typeof value !== "object" || Array.isArray(value)) {
    return { status: 400, code: "invalid_request" };
  }
  const body = value as Record<string, unknown>;
  for (const key of Object.keys(body)) {
    if (!knownFields.has(key)) return { status: 400, code: "invalid_request" };
  }
  if (
    typeof body.email !== "string" ||
    typeof body.password !== "string" ||
    typeof body.username !== "string" ||
    typeof body.is_adult !== "boolean" ||
    (body.platform !== "web" && body.platform !== "android")
  ) {
    return { status: 400, code: "invalid_request" };
  }
  if (
    body.turnstile_token !== undefined &&
    typeof body.turnstile_token !== "string"
  ) {
    return { status: 400, code: "invalid_request" };
  }
  return {
    email: body.email,
    password: body.password,
    username: body.username,
    is_adult: body.is_adult,
    platform: body.platform,
    turnstile_token: body.turnstile_token as string | undefined,
  };
}

export async function signUp(
  body: SignUpBody,
  address: string,
  services: SignUpServices,
): Promise<{ status: 201 } | SignUpFailure> {
  if (!(await services.allowAttempt(address))) {
    return { status: 429, code: "too_many_attempts" };
  }

  if (body.platform === "web") {
    if (!body.turnstile_token) return { status: 422, code: "captcha_failed" };
    const captcha = await services.checkCaptcha(body.turnstile_token);
    if (captcha === "unavailable") {
      return { status: 502, code: "service_failed" };
    }
    if (captcha === "failed") return { status: 422, code: "captcha_failed" };
  }

  if (!body.is_adult) return { status: 422, code: "not_adult" };
  if (!body.username) return { status: 422, code: "username_not_allowed" };
  if (
    !usernamePattern.test(body.username) ||
    reserved.has(body.username.toLowerCase())
  ) {
    return { status: 422, code: "username_not_allowed" };
  }
  if (body.password.length < 8 || body.password.length > 64) {
    return { status: 422, code: "password_not_allowed" };
  }
  if (!body.email.includes("@")) {
    return { status: 400, code: "invalid_request" };
  }

  if (await services.emailIsTaken(body.email)) {
    return { status: 422, code: "email_taken" };
  }
  if (!(await services.usernameIsFree(body.username))) {
    return { status: 422, code: "username_taken" };
  }

  const created = await services.createAccount(body);
  if (created === "email_taken") return { status: 422, code: "email_taken" };
  if (created === "username_taken") {
    return { status: 422, code: "username_taken" };
  }

  try {
    await services.sendVerification(body.email);
  } catch {
    // R-ACC-62: signing up still succeeds if the email cannot be sent.
  }

  return { status: 201 };
}
