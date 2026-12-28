import { readBody, signUp, type SignUpServices } from "./sign_up.ts";

const cors = {
  "Access-Control-Allow-Origin": Deno.env.get("WEB_APP_URL") ?? "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

function json(status: number, body: unknown): Response {
  return new Response(status === 201 ? null : JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

function services(): SignUpServices {
  const url = Deno.env.get("SUPABASE_URL") ?? "";
  const secret = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ??
    Deno.env.get("SUPABASE_SECRET_KEY") ?? "";
  const turnstileSecret = Deno.env.get("TURNSTILE_SECRET_KEY") ?? "";

  const adminHeaders = {
    Authorization: `Bearer ${secret}`,
    apikey: secret,
    "Content-Type": "application/json",
  };

  return {
    async emailIsTaken(email) {
      const response = await fetch(`${url}/rest/v1/rpc/email_is_taken`, {
        method: "POST",
        headers: adminHeaders,
        body: JSON.stringify({ p_email: email }),
      });
      if (!response.ok) return false;
      return await response.json() as boolean;
    },
    async usernameIsFree(username) {
      const response = await fetch(`${url}/rest/v1/rpc/username_is_free`, {
        method: "POST",
        headers: adminHeaders,
        body: JSON.stringify({ p_username: username }),
      });
      if (!response.ok) return false;
      return await response.json() as boolean;
    },
    async createAccount(body) {
      const response = await fetch(`${url}/auth/v1/admin/users`, {
        method: "POST",
        headers: adminHeaders,
        body: JSON.stringify({
          email: body.email,
          password: body.password,
          email_confirm: true,
          app_metadata: { created_by: "sign_up" },
          user_metadata: { username: body.username, is_adult: body.is_adult },
        }),
      });
      if (response.ok) return "created";
      const error = await response.json() as { msg?: string; message?: string };
      const text = `${error.msg ?? ""} ${error.message ?? ""}`.toLowerCase();
      if (text.includes("already") || text.includes("registered")) {
        return "email_taken";
      }
      return "username_taken";
    },
    async sendVerification(email) {
      const response = await fetch(`${url}/auth/v1/otp`, {
        method: "POST",
        headers: {
          apikey: Deno.env.get("SUPABASE_ANON_KEY") ?? secret,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ email, create_user: false }),
      });
      if (!response.ok) throw new Error("email");
    },
    async checkCaptcha(token) {
      try {
        const response = await fetch(
          "https://challenges.cloudflare.com/turnstile/v0/siteverify",
          {
            method: "POST",
            headers: { "Content-Type": "application/x-www-form-urlencoded" },
            body: new URLSearchParams({
              secret: turnstileSecret,
              response: token,
            }),
          },
        );
        if (!response.ok) return "unavailable";
        const data = await response.json() as { success?: boolean };
        return data.success ? "passed" : "failed";
      } catch {
        return "unavailable";
      }
    },
    async allowAttempt(address) {
      const response = await fetch(`${url}/rest/v1/rpc/claim_request`, {
        method: "POST",
        headers: adminHeaders,
        body: JSON.stringify({
          p_action: "sign_up",
          p_address: address,
          p_limit: 10,
        }),
      });
      if (!response.ok) return true;
      return await response.json() as boolean;
    },
  };
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: cors });
  }
  if (request.method !== "POST") {
    return json(400, { code: "invalid_request" });
  }

  let raw: unknown;
  try {
    raw = await request.json();
  } catch {
    return json(400, { code: "invalid_request" });
  }

  const body = readBody(raw);
  if ("code" in body) return json(body.status, { code: body.code });

  const address = request.headers.get("x-forwarded-for")?.split(",")[0]
    ?.trim() ?? "unknown";
  const result = await signUp(body, address, services());
  if ("code" in result) return json(result.status, { code: result.code });
  return json(201, {});
});
