import prisma from '../config/prisma';

interface RegistrarLogInput {
  nivel?: string;
  origem: string;
  acao?: string;
  mensagem: string;
  detalhes?: unknown;
  id_usuario?: number | null;
  ip_address?: string;
  metodo_http?: string;
  endpoint?: string;
  status_code?: number | null;
}

interface BuscarLogsInput {
  nivel?: string;
  origem?: string;
  id_usuario?: number | null;
  data_inicio?: string;
  data_fim?: string;
  limite?: number;
  offset?: number;
}

export class LogsProceduresService {
  private serializarDetalhes(detalhes: unknown): string | null {
    if (detalhes === undefined || detalhes === null) {
      return null;
    }

    if (typeof detalhes === 'string') {
      return detalhes;
    }

    return JSON.stringify(detalhes);
  }

  async registrarLog(input: RegistrarLogInput) {
    await prisma.$queryRawUnsafe(
      'CALL sp_registrar_log_banco(?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      input.nivel ?? 'INFO',
      input.origem,
      input.acao ?? null,
      input.mensagem,
      this.serializarDetalhes(input.detalhes),
      input.id_usuario ?? null,
      input.ip_address ?? null,
      input.metodo_http ?? null,
      input.endpoint ?? null,
      input.status_code ?? null
    );

    return { mensagem: 'Log registrado com sucesso' };
  }

  async registrarErro(input: Omit<RegistrarLogInput, 'nivel'>) {
    await prisma.$queryRawUnsafe(
      'CALL sp_registrar_log_erro(?, ?, ?, ?, ?, ?, ?, ?, ?)',
      input.origem,
      input.acao ?? null,
      input.mensagem,
      this.serializarDetalhes(input.detalhes),
      input.id_usuario ?? null,
      input.ip_address ?? null,
      input.metodo_http ?? null,
      input.endpoint ?? null,
      input.status_code ?? null
    );

    return { mensagem: 'Log de erro registrado com sucesso' };
  }

  async buscarLogs(input: BuscarLogsInput) {
    const resultado = await prisma.$queryRawUnsafe(
      'CALL sp_buscar_logs_banco(?, ?, ?, ?, ?, ?, ?)',
      input.nivel ?? null,
      input.origem ?? null,
      input.id_usuario ?? null,
      input.data_inicio ?? null,
      input.data_fim ?? null,
      input.limite ?? 100,
      input.offset ?? 0
    );

    return resultado;
  }

  async limparLogsAntigos(dias?: number) {
    await prisma.$queryRawUnsafe(
      'CALL sp_limpar_logs_antigos(?)',
      dias ?? 90
    );

    return { mensagem: 'Limpeza de logs executada com sucesso', dias: dias ?? 90 };
  }
}
