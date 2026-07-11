# 🎮 Escape Room (Oficial)

[![Project Status: Active](https://img.shields.io/badge/Status-Ativo-success.svg)](#)
[![Platform](https://img.shields.io/badge/Plataforma-Windows%2010%20%7C%2011-blue.svg)](#)
[![Framework](https://img.shields.io/badge/Framework-WPF%20%2F%20.NET%2010.0-purple.svg)](#)
[![Developer](https://img.shields.io/badge/Desenvolvedor-Gabriel%20Micael-darkgreen.svg)](#)
[![Company](https://img.shields.io/badge/Empresa-LiberaEdTech-purple.svg)](#)

O **Escape Room (Oficial)** é um jogo digital educativo e interativo desenvolvido em WPF (Windows Presentation Foundation) com C# para o projeto **PIBID Matemática** (IFRJ - Campus Volta Redonda). O jogo desafia os jogadores a decifrarem enigmas matemáticos para escaparem de uma sala virtual antes que o tempo limite se esgote.

---

## 📸 Demonstração e Visual do Jogo

Abaixo estão capturas de tela mostrando o visual moderno e as principais funcionalidades do jogo:

### 1. Painel Inicial (Enigmas)
A interface de jogo apresenta uma estética moderna e imersiva para prender a atenção do aluno/usuário.
![Painel Inicial](docs/screenshots/painel%20com%20senhas%20principal.png)

### 2. Painel de Configurações
Permite configurar as senhas corretas dos enigmas, o tempo limite do jogo e o comportamento geral.
![Configurações](docs/screenshots/Configurações.png)

### 3. Central de Instalação e Arquivos
Interface integrada para alteração e gerenciamento de arquivos do banco de dados local.
![Alterar Arquivos](docs/screenshots/Alterrar%20arquivos.png)

*(Veja a galeria completa de capturas de tela na pasta [docs/screenshots](docs/screenshots/))*

---

## 🛠️ Tecnologias e Frameworks

* **Linguagem**: C# (moderno, .NET 10.0)
* **Interface Gráfica**: WPF (Windows Presentation Foundation) com XAML e aceleração de hardware.
* **Empacotamento**: Script automatizado PowerShell para empacotamento nativo Windows MSIX (Pronto para a Microsoft Store).
* **Banco de Dados**: Configuração dinâmica baseada em arquivos JSON (`config.json`).

---

## 📂 Estrutura do Repositório

```
├── src/
│   ├── EscapeRoomApp/         # Código-fonte principal do jogo educativo (WPF)
│   └── EscapeRoomWrapper/     # Código do executável de inicialização (Wrapper C#)
├── packaging/
│   └── build_package.ps1      # Script automatizado de geração do pacote MSIX
└── docs/
    └── screenshots/           # Capturas de tela demonstrativas para o README
```

---

## ⚠️ Gerenciamento de Arquivos Grandes (Git LFS)

O jogo utiliza vídeos e arquivos de mídia pesados integrados no executável (como `intro.mp4` e `sucesso.mp4`). Para evitar problemas de upload no GitHub (limite de 100 MB por arquivo), o repositório está configurado para usar o **Git LFS** (Large File Storage).

### Como clonar/enviar arquivos grandes:
Antes de fazer alterações em arquivos de vídeo ou clonar o projeto completo, garanta que possui o Git LFS instalado na sua máquina:

1. Baixe e instale o Git LFS pelo site oficial ou via terminal:
   ```bash
   git lfs install
   ```
2. Ao realizar o clone ou push, o Git gerenciará os vídeos pesados automaticamente conforme configurado no arquivo `.gitattributes`.

---

## 🚀 Como Executar e Compilar o Projeto

### Pré-requisitos:
* **SDK do .NET 10.0** ou superior instalado.
* **Visual Studio 2022** (com suporte a soluções `.slnx` do .NET 10) ou VS Code com kit de desenvolvimento C#.
* Sistema Operacional Windows 10 ou Windows 11.

### Passos para rodar localmente:
1. Abra a solução [EscapeRoom.slnx](EscapeRoom.slnx) no Visual Studio.
2. Defina o projeto `EscapeRoomApp` como o projeto de inicialização (*Startup Project*).
3. Compile e execute em modo `Debug` ou `Release`.

### Gerando o Pacote MSIX (para Microsoft Store):
Execute o script PowerShell localizado na pasta `packaging/`:
```powershell
./packaging/build_package.ps1 -Version "1.2.2.0"
```
Isso compilará o Wrapper, organizará as mídias e gerará o arquivo `EscapeRoom_Final.msix` pronto para publicação no Partner Center da Microsoft.

---

## 📧 Contato e Suporte

Caso precise de ajuda, queira sugerir novas melhorias ou reportar problemas:

* **Site Oficial**: [liberaedtech.pages.dev](https://liberaedtech.pages.dev/)
* **E-mail de Suporte**: [liberaedtech@gmail.com](https://mail.google.com/mail/?view=cm&fs=1&to=liberaedtech@gmail.com)
* **Desenvolvedor**: Gabriel Micael Duarte de Freitas
* **Organização**: LiberaEdTech
