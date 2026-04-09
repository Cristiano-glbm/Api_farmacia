import { Response } from 'express';
import { AuthRequest } from '../middleware/auth';
import { LogsProceduresService } from '../services/LogsProceduresService';

const logsProceduresService = new LogsProceduresService();

export class LogsProceduresController {
  async registrar(req: AuthRequest, res: Response) {
    try {
      const {
        nivel,
        origem,
        acao,
        mensagem,
        detalhes,
        id_usuario,
        ip_address,
        metodo_http,
        endpoint,
        status_code,
      } = req.body;

      if (!origem || !mensagem) {
        return res.status(400).json({
          erro: 'origem e mensagem são obrigatórios',
        });
      }

      const resultado = await logsProceduresService.registrarLog({
        nivel,
        origem,
        acao,
        mensagem,
        detalhes,
        id_usuario: id_usuario ?? req.usuario?.id_usuario ?? null,
        ip_address: ip_address ?? req.ip,
        metodo_http: metodo_http ?? req.method,
        endpoint: endpoint ?? req.originalUrl,
        status_code,
      });

      return res.status(201).json(resultado);
    } catch (error: any) {
      return res.status(400).json({
        erro: error.message || 'Erro ao registrar log',
      });
    }
  }

  async registrarErro(req: AuthRequest, res: Response) {
    try {
      const {
        origem,
        acao,
        mensagem,
        detalhes,
        id_usuario,
        ip_address,
        metodo_http,
        endpoint,
        status_code,
      } = req.body;

      if (!origem || !mensagem) {
        return res.status(400).json({
          erro: 'origem e mensagem são obrigatórios',
        });
      }

      const resultado = await logsProceduresService.registrarErro({
        origem,
        acao,
        mensagem,
        detalhes,
        id_usuario: id_usuario ?? req.usuario?.id_usuario ?? null,
        ip_address: ip_address ?? req.ip,
        metodo_http: metodo_http ?? req.method,
        endpoint: endpoint ?? req.originalUrl,
        status_code,
      });

      return res.status(201).json(resultado);
    } catch (error: any) {
      return res.status(400).json({
        erro: error.message || 'Erro ao registrar log de erro',
      });
    }
  }

  async buscar(req: AuthRequest, res: Response) {
    try {
      const nivel = req.query.nivel as string | undefined;
      const origem = req.query.origem as string | undefined;
      const idUsuarioQuery = req.query.id_usuario as string | undefined;
      const dataInicio = req.query.data_inicio as string | undefined;
      const dataFim = req.query.data_fim as string | undefined;
      const limiteQuery = req.query.limite as string | undefined;
      const offsetQuery = req.query.offset as string | undefined;

      const resultado = await logsProceduresService.buscarLogs({
        nivel,
        origem,
        id_usuario: idUsuarioQuery ? parseInt(idUsuarioQuery, 10) : null,
        data_inicio: dataInicio,
        data_fim: dataFim,
        limite: limiteQuery ? parseInt(limiteQuery, 10) : 100,
        offset: offsetQuery ? parseInt(offsetQuery, 10) : 0,
      });

      return res.status(200).json({
        logs: resultado,
      });
    } catch (error: any) {
      return res.status(400).json({
        erro: error.message || 'Erro ao buscar logs',
      });
    }
  }

  async limpar(req: AuthRequest, res: Response) {
    try {
      const { dias } = req.body;

      const resultado = await logsProceduresService.limparLogsAntigos(
        dias ? parseInt(String(dias), 10) : undefined
      );

      return res.status(200).json(resultado);
    } catch (error: any) {
      return res.status(400).json({
        erro: error.message || 'Erro ao limpar logs antigos',
      });
    }
  }
}
