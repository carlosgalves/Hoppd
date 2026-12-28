import { assertEquals } from "@std/assert";
import { readBody, signUp, type SignUpServices } from "./sign_up.ts";

function fake(overrides: Partial<SignUpServices> = {}): SignUpServices {
  return {
    emailIsTaken: () => Promise.resolve(false),
    usernameIsFree: () => Promise.resolve(true),
    createAccount: () => Promise.resolve("created"),
    sendVerification: () => Promise.resolve(),
    checkCaptcha: () => Promise.resolve("passed"),
    allowAttempt: () => Promise.resolve(true),
    ...overrides,
  };
}

const valid = {
  email: "ana@example.com",
  password: "password",
  username: "ana_porto",
  is_adult: true,
  platform: "android" as const,
};

Deno.test("R-ACC-02: an address that differs only in case is refused as email_taken", async () => {
  const result = await signUp(
    { ...valid, email: "ANA@example.com" },
    "1.1.1.1",
    fake({ emailIsTaken: () => Promise.resolve(true) }),
  );
  assertEquals(result, { status: 422, code: "email_taken" });
});

Deno.test("R-ACC-04: signing up without a username or the 18+ declaration is refused", async () => {
  const noUsername = await signUp(
    { ...valid, username: "" },
    "1.1.1.1",
    fake(),
  );
  const notAdult = await signUp(
    { ...valid, is_adult: false },
    "1.1.1.1",
    fake(),
  );
  assertEquals(noUsername, { status: 422, code: "username_not_allowed" });
  assertEquals(notAdult, { status: 422, code: "not_adult" });
});

Deno.test("R-ACC-09: a missing or wrong CAPTCHA is refused on the web, and none is asked for on Android", async () => {
  const missing = await signUp(
    { ...valid, platform: "web" },
    "1.1.1.1",
    fake(),
  );
  const wrong = await signUp(
    { ...valid, platform: "web", turnstile_token: "nope" },
    "1.1.1.1",
    fake({ checkCaptcha: () => Promise.resolve("failed") }),
  );
  const android = await signUp(valid, "1.1.1.1", fake());
  assertEquals(missing, { status: 422, code: "captcha_failed" });
  assertEquals(wrong, { status: 422, code: "captcha_failed" });
  assertEquals(android, { status: 201 });
});

Deno.test("R-ACC-10: too many attempts are refused for a while", async () => {
  const result = await signUp(
    valid,
    "1.1.1.1",
    fake({ allowAttempt: () => Promise.resolve(false) }),
  );
  assertEquals(result, { status: 429, code: "too_many_attempts" });
});

Deno.test("R-ACC-62: signing up succeeds even if the email can't be sent", async () => {
  const result = await signUp(
    valid,
    "1.1.1.1",
    fake({
      sendVerification: () => Promise.reject(new Error("smtp")),
    }),
  );
  assertEquals(result, { status: 201 });
});

Deno.test("R-ACC-08: a password of 65 characters is refused", async () => {
  const result = await signUp(
    { ...valid, password: "a".repeat(65) },
    "1.1.1.1",
    fake(),
  );
  assertEquals(result, { status: 422, code: "password_not_allowed" });
});

Deno.test("unknown fields are refused", () => {
  const result = readBody({ ...valid, extra: true });
  assertEquals(result, { status: 400, code: "invalid_request" });
});
