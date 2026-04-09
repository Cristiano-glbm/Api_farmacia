import { Router } from 'express';
import { autenticacao } from '../middleware/auth';
import { LogsProceduresController } from '../controllers/LogsProceduresController';

const router = Router();
const controller = new LogsProceduresController();

router.post('/procedures/registrar', autenticacao, (req, res) => controller.registrar(req, res));
router.post('/procedures/erro', autenticacao, (req, res) => controller.registrarErro(req, res));
router.get('/procedures/buscar', autenticacao, (req, res) => controller.buscar(req, res));
router.delete('/procedures/limpar-antigos', autenticacao, (req, res) => controller.limpar(req, res));

export default router;
