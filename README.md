# c-project-template

Modern C project template with a complete tooling setup: CMake build system, CMocka unit tests, coverage, sanitizers, Valgrind, static analysis, and GitHub Actions CI.

## Tooling

| Tool | Purpose |
|------|---------|
| **CMake 3.20+** | Build system |
| **CMocka** | Unit testing with mock support |
| **gcov + lcov** | Code coverage |
| **AddressSanitizer + UBSan** | Memory and undefined-behavior detection |
| **Valgrind** | Memory leak and error detection |
| **clang-tidy** | Static analysis (AST-based, flow, CERT) |
| **cppcheck** | Static analysis (buffers, structs, threadsafety, y2038) |
| **clang-format** | Code formatting |
| **GitHub Actions** | CI (6 jobs) |
| **act** | Run CI locally via Docker |

## Quickstart

Todos os targets rodam dentro do container Docker por padrão — nenhuma ferramenta precisa ser instalada além do Docker.

```bash
make docker-build   # constrói a imagem dev (uma vez)
make test           # roda dentro do container automaticamente
```

Para rodar localmente sem Docker:

```bash
USE_DOCKER=0 make test
```

<details>
<summary>Instalar dependências localmente</summary>

```bash
# Arch
sudo pacman -S cmake gcc lcov valgrind clang python-cppcheck

# Ubuntu/Debian
sudo apt-get install cmake gcc lcov valgrind clang clang-tidy clang-format cppcheck libcmocka-dev
```
</details>

## Estrutura

```
.
├── .github/workflows/ci.yml  # GitHub Actions (6 jobs)
├── cmake/
│   └── CodeCoverage.cmake    # lcov integration
├── lib/
│   ├── calc.h / calc.c       # módulos de biblioteca
├── src/
│   └── main.c                # entry point
├── tests/
│   └── test_calc.c           # CMocka tests
├── .actrc                    # act usa a imagem local dev
├── .clang-format
├── .clang-tidy
├── Dockerfile.dev
└── Makefile
```

## Comandos

Todos os targets abaixo rodam no Docker por padrão (`USE_DOCKER=1`).

```bash
make test           # build + testes
make coverage       # relatório lcov  → build-docker/coverage_html/index.html
make sanitizers     # ASan + UBSan
make valgrind       # Valgrind memory check
make tidy           # clang-tidy
make cppcheck       # cppcheck → build-docker/cppcheck-html/index.html
make format         # clang-format in-place (sempre local)
make clean          # remove todos os diretórios de build
```

## CI localmente com act

[act](https://github.com/nektos/act) simula o GitHub Actions localmente. O `.actrc` já está configurado para usar a imagem `c-project-template-dev`.

```bash
# instalar (Arch)
yay -S act

# instalar (outros)
curl -s https://raw.githubusercontent.com/nektos/act/master/install.sh | sudo bash
```

```bash
make docker-build        # pré-requisito: constrói a imagem
act                      # roda todos os jobs
act -j build-and-test    # roda um job específico
act --list               # lista os jobs disponíveis
act -j build-and-test | tee act-output.log  # salva output
```

### Resultados por job

| Job | Como ver o resultado |
|-----|---------------------|
| `build-and-test`, `sanitizers`, `valgrind` | Output direto no terminal |
| `static-analysis` | Erros inline: `file:line:col: error: [check-name]` |
| `cppcheck` | `make cppcheck` → `build-docker/cppcheck-html/index.html` |
| `coverage` | `make coverage` → `build-docker/coverage_html/index.html` |

> Para jobs com relatório HTML, prefira `make cppcheck` / `make coverage` — o resultado fica no host, não dentro do container.

## CI jobs

| Job | O que verifica |
|-----|---------------|
| `build-and-test` | Build limpo + todos os testes |
| `sanitizers` | ASan (leaks, heap/stack) + UBSan |
| `valgrind` | Memory leaks e acessos inválidos |
| `static-analysis` | clang-tidy, warnings as errors |
| `cppcheck` | `--enable=all`, addons threadsafety e y2038 |
| `coverage` | Relatório lcov (artifact download na aba Actions) |
