# Bolinhas para Android

O jogo (`../index.html`) roda dentro de um WebView em tela cheia, sem internet e sem nenhuma permissão.

## Gerar o APK

Precisa de Java 17+, Python 3, curl e unzip. Não precisa de Android Studio nem do Android SDK.

    KEYPASS=senha-da-chave ./build.sh

O APK sai em `build/Bolinhas.apk`. Na primeira vez o script baixa as ferramentas do Maven Central para `.ferramentas/`.

## Chave de assinatura

A chave não fica no repositório. Coloque o arquivo `bolhinhas.p12` em `chave/` antes de gerar o APK (a senha vai na variável `KEYPASS`, nunca no código). Sem ela o script cria uma chave nova, e o celular só aceita atualizar o app se o APK novo vier assinado com a mesma chave do instalado.

## Detalhes

- Pacote `br.krdevs.bolhinhas`, Android 7.0 ou mais novo
- Tela cheia imersiva, tela sempre acesa, orientação em pé
- O botão Voltar não fecha o jogo
- No menu dos adultos, a dica de travar o celular aponta para o Fixar app do Android
- O progresso fica salvo no próprio app
