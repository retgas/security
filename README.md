# Escáneres de seguridad para los PR de `retgas`

Este repo es **público**: aquí solo hay workflows, nunca resultados de escaneos. El escaneo
semanal de la org, sus hallazgos y el agente de corrección viven en un repo privado.

| Workflow | Qué hace | Dónde corre |
|---|---|---|
| [`semgrep-security.yml`](.github/workflows/semgrep-security.yml) | SAST con `p/security-audit`. Bloquea solo los hallazgos **nuevos** del PR (`--baseline-commit`) | Exigido por los rulesets `master_protection` y `main_protection` en los PR de **todos** los repos de la org |
| [`gitleaks-security.yml`](.github/workflows/gitleaks-security.yml) | Secretos en los commits del PR o del push | Plantilla para copiar en un repo |
| [`trivy-security.yml`](.github/workflows/trivy-security.yml) | Dependencias vulnerables (altas y críticas) y secretos en el árbol | Plantilla para copiar en un repo |

## Reglas para editar

- **Cambiar `semgrep-security.yml` afecta a todos los repos.** Los rulesets lo leen de
  `refs/heads/master`, así que el cambio entra en vigor al fusionar.
- Las actions van fijadas por SHA, con la versión en un comentario. Los binarios se bajan con
  la versión fijada y se verifican con sha256.
- Nada de secretos, hallazgos ni nombres de repos privados en este repo. Sus logs y su historial
  son públicos.
