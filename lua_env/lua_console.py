"""Abre um jupyter console com o kernel xlua, já com o nvimlib carregado."""

import sys

from jupyter_client.manager import start_new_kernel
from jupyter_console import ptshell
from jupyter_console.app import ZMQTerminalIPythonApp

# Atribuição em vez de chamada solta: assim o kernel não exibe
# a tabela vim inteira como resultado da célula.
CODIGO_INICIAL = 'local _ = require("nvimlib")'

# O xeus-lua informa pygments_lexer vazio; sem isso o console fica sem cores.
_get_lexer_original = ptshell.get_pygments_lexer
ptshell.get_pygments_lexer = lambda nome: _get_lexer_original(nome or "lua")

km, kc = start_new_kernel(kernel_name="xlua")

try:
    resposta = kc.execute_interactive(CODIGO_INICIAL, timeout=30)
    if resposta["content"]["status"] != "ok":
        print(
            "[lua_console] Falha ao carregar o nvimlib:",
            resposta["content"].get("evalue"),
            file=sys.stderr,
        )
    kc.stop_channels()

    # Conecta o console (no mesmo processo) ao kernel que já está rodando
    ZMQTerminalIPythonApp.launch_instance(argv=["--existing", km.connection_file])
finally:
    km.shutdown_kernel(now=True)
