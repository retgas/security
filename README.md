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

## Hook local de Gitleaks (antes de cada commit)

Revisa con Gitleaks lo que está en staging y **no deja crear el commit** si encuentra un secreto:
el secreto nunca llega a GitHub. Reemplaza en parte al *push protection* de GitHub, que es pago en
repos privados. Se instala una vez por máquina y cubre todos los repos:

```bash
git clone https://github.com/retgas/security.git && bash security/hooks/install.sh
```

- Instala `gitleaks` con Homebrew si falta y fija `core.hooksPath` global en
  `~/.config/git/hooks-retgas`.
- Los hooks propios de cada repo (`.git/hooks/*`) se siguen corriendo después: el instalador los
  encadena.
- No pisa un `core.hooksPath` global que ya exista. Un repo con `core.hooksPath` **local** (por
  ejemplo `.githooks`) no usa este hook: hay que agregar `gitleaks git --pre-commit --staged` a
  su propio `pre-commit`.
- Falso positivo: agregar la huella a `.gitleaksignore` del repo, o `SKIP_GITLEAKS=1 git commit …`
  una vez. `git commit --no-verify` también lo salta.
- Quitarlo: `bash security/hooks/install.sh --remove`.

Es una ayuda en la máquina de cada quien y se puede saltar. Lo que sí se exige es el escaneo en
los PR y el escaneo semanal.
