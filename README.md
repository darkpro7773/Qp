# Q+ - Lenguaje de Programación para Sistemas Operativos

Q+ es un lenguaje de programación profesional diseñado específicamente para la creación de sistemas operativos desde cero, combinando la seguridad de Rust con el control de bajo nivel de C y la simplicidad de Zig.

## Características Principales

- **Safety-first**: Seguridad por defecto con escapes controlados
- **Zero-cost abstractions**: Sin overhead en runtime
- **Memory safety**: Sin undefined behavior por defecto
- **Comptime evaluation**: Computación en tiempo de compilación
- **Sistema de seguridad integrado**: Detección automática de vulnerabilidades
- **Motor de IA integrado**: Autocompletado y análisis inteligente
- **Toolchain completo**: Compilador, IDE, depurador y librerías estándar

## Estructura del Proyecto

```
q+/
├── compiler/           # Compilador Q+
├── security/          # Analizador de seguridad
├── ai/               # Motor de IA integrado
├── ide/              # IDE oficial de Q+
├── stdlib/           # Librerías estándar
├── examples/         # Ejemplos y demos
├── docs/             # Documentación
└── tools/            # Herramientas auxiliares
```

## Quick Start

```bash
# Instalar Q+
curl -sSL https://get.qplus-lang.sh | sh

# Compilar un programa
qpc build main.q+

# Ejecutar en QEMU
qpc run main.q+

# Iniciar el IDE
qide .
```

## Licencia

MIT License - Ver LICENSE para más detalles.
