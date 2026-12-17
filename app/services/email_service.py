from __future__ import annotations

from email.message import EmailMessage
import smtplib

from app.core.config import settings


def send_password_reset_email(
    to_email: str,
    reset_code: str,
    expires_in_minutes: int = 15,
) -> None:
    """Send a 6-digit password reset verification code via configured SMTP."""
    if not settings.is_smtp_configured:
        raise RuntimeError("SMTP is not configured.")

    sender = settings.smtp_from_email or settings.smtp_username or "no-reply@smartrecipe.gbusray.com"
    msg = EmailMessage()
    msg["Subject"] = "SmartRecipe — Şifre Sıfırlama Kodu / Password Reset Code"
    msg["From"] = f"SmartRecipe <{sender}>"
    msg["To"] = to_email

    msg.set_content(
        f"Merhaba,\n\n"
        f"SmartRecipe şifre sıfırlama kodun: {reset_code}\n"
        f"Bu kod {expires_in_minutes} dakika boyunca geçerlidir.\n\n"
        f"---\n"
        f"Hello,\n"
        f"Your SmartRecipe password reset code is: {reset_code}\n"
        f"This code expires in {expires_in_minutes} minutes.\n"
    )

    msg.add_alternative(
        f"""
        <div style="font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; max-width: 480px; margin: 0 auto; padding: 24px; border: 1px solid #e2e8f0; border-radius: 16px;">
          <h2 style="margin: 0 0 8px; color: #0f172a;">Smart<span style="color: #a855f7;">Recipe</span></h2>
          <p style="color: #475569; font-size: 14px; line-height: 1.6;">
            Şifreni sıfırlamak için aşağıdaki 6 haneli doğrulama kodunu kullanabilirsin ({expires_in_minutes} dakika geçerlidir):
          </p>
          <div style="margin: 20px 0; padding: 16px; background: #f8fafc; border: 1px dashed #cbd5e1; border-radius: 12px; text-align: center; font-size: 28px; font-weight: 800; letter-spacing: 8px; color: #7e22ce; font-family: monospace;">
            {reset_code}
          </div>
          <p style="color: #94a3b8; font-size: 12px; margin: 0;">
            Bu isteği sen yapmadıysan bu e-postayı görmezden gelebilirsin.
          </p>
        </div>
        """,
        subtype="html",
    )

    host = str(settings.smtp_host).strip()
    port = int(settings.smtp_port)
    username = str(settings.smtp_username).strip()
    # Strip spaces in case a 16-char Gmail App Password was pasted with spaces
    password = str(settings.smtp_password).replace(" ", "").strip()

    if port == 465:
        with smtplib.SMTP_SSL(host, port, timeout=15) as server:
            server.login(username, password)
            server.send_message(msg)
    else:
        with smtplib.SMTP(host, port, timeout=15) as server:
            server.ehlo()
            if settings.smtp_use_tls:
                server.starttls()
                server.ehlo()
            server.login(username, password)
            server.send_message(msg)
