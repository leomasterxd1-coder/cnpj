import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../models/cnpj_response.dart';
import '../utils/documento_formatter.dart';
import '../share/relatorio_cnpj.dart';
import '../core/paleta.dart';
import '../services/storage_service.dart';

class DetailScreen extends StatefulWidget {
  final CnpjResponse data;

  const DetailScreen({super.key, required this.data});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  CnpjResponse get data => widget.data;
  String? _logoPath;

  @override
  void initState() {
    super.initState();
    _carregarLogo();
  }

  Future<void> _carregarLogo() async {
    final path = await StorageService().loadLogoPath();
    if (mounted) setState(() => _logoPath = path);
  }

  // Cores seguem o tema ativo (claro/escuro)
  late Color bg;
  late Color card;
  late Color border;
  late Color primary;
  late Color highlight;
  late Color textPrimary;
  late Color textSecondary;
  late Color success;
  late Color warning;
  late Color error;
  late Color textMuted;
  late Color boxBg;

  void _carregarPaleta(BuildContext context) {
    final p = PaletaTema.of(context);
    bg = p.bg;
    card = p.card;
    border = p.border;
    primary = p.primary;
    highlight = p.primary;
    textPrimary = p.textPrimary;
    textSecondary = p.textSecondary;
    success = p.success;
    warning = p.warning;
    error = p.error;
    textMuted = p.muted;
    boxBg = p.box;
  }

  static Color _statusColor(String? status) {
    if (status == null) return const Color(0xFF94A3B8);
    final s = status.toLowerCase();
    if (s == 'ativo' || s == 'at') return const Color(0xFF22C55E);
    if (s == 'suspenso' || s == 'sp') return const Color(0xFFF59E0B);
    if (s == 'inapto' || s == 'in') return const Color(0xFFEF4444);
    return const Color(0xFF94A3B8);
  }

  static String _statusText(String? status) {
    if (status == null) return '';
    final s = status.toLowerCase();
    if (s == 'at' || s == 'ativo') return 'Ativo';
    if (s == 'sp' || s == 'suspenso') return 'Suspenso';
    if (s == 'in' || s == 'inapto') return 'Inapto';
    return status;
  }

  String _cnpjFormat(String? cnpj) {
    final c = cnpj ?? '';
    if (c.length != 14) return c;
    return '${c.substring(0, 2)}.${c.substring(2, 5)}.'
        '${c.substring(5, 8)}/${c.substring(8, 12)}-${c.substring(12)}';
  }

  String formatTelefone(String? ddd, String? numero) {
    if (ddd == null || numero == null) return '';
    final n = numero.length == 8
        ? '${numero.substring(0, 4)}-${numero.substring(4)}'
        : '${numero.substring(0, 5)}-${numero.substring(5)}';
    return '($ddd) $n';
  }

  void _copyToClipboard(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copiado!'),
        backgroundColor: success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _carregarPaleta(context);
    final est = data.estabelecimento;
    final socios = data.socios;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(
          data.razaoSocial ?? 'Detalhes',
          style: TextStyle(fontSize: 16, color: textPrimary),
        ),
        backgroundColor: card,
        foregroundColor: textPrimary,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(0),
          child: Divider(height: 1, color: border),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.image_outlined, size: 20),
            tooltip: 'Compartilhar imagem',
            onPressed: () => compartilharImagemRelatorio(context, data),
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
            tooltip: 'Compartilhar PDF',
            onPressed: () => compartilharPdfRelatorio(context, data),
          ),
          IconButton(
            icon: const Icon(Icons.copy_rounded, size: 20),
            tooltip: 'Copiar dados',
            onPressed: () {
              final text = _buildShareText();
              _copyToClipboard(context, text, 'Dados');
            },
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded, size: 20),
            tooltip: 'Compartilhar',
            onPressed: () {
              final text = _buildShareText();
              Share.share(text);
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildHeader(context),
            const SizedBox(height: 12),
            _buildSection('Dados da Empresa', [
              _row('Razão Social', data.razaoSocial),
              _row('Nome Fantasia', est?.nomeFantasia),
              _row('Porte', data.porte?.descricao),
              _row('Capital Social',
                  formatCapitalSocial(data.capitalSocial)),
              _row('Abertura', est?.dataInicioAtividade),
              _row('Situação', _statusText(est?.situacaoCadastral),
                  _statusBadge(est?.situacaoCadastral)),
              _row('Natureza Jurídica', data.naturezaJuridica?.descricao),
              _row('Atividade Principal', est?.atividadePrincipal?.descricao),
            ]),
            const SizedBox(height: 12),
            _buildSection('Localização', [
              _row('Endereço',
                  '${est?.tipoLogradouro ?? ''} ${est?.logradouro ?? ''} ${est?.numero ?? ''}'),
              _row('Bairro', est?.bairro),
              _row('CEP', formatCep(est?.cep)),
              _row(
                  'Cidade/UF',
                  '${est?.cidade?.nome ?? ''}/${est?.estado?.sigla ?? ''}'),
            ]),
            SizedBox(height: 12),
            _buildSection('Contato', [
              _row('E-mail', est?.email),
              _row('Telefone', formatTelefone(est?.ddd1, est?.telefone1)),
            ]),
            if (socios != null && socios.isNotEmpty) ...[
              SizedBox(height: 12),
              _buildSection('Sócios (${socios.length})',
                  socios.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: boxBg,
                          border: Border.all(color: border),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.nome ?? '-',
                              style: TextStyle(
                                  color: textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500)),
                          if (s.qualificacaoSocio?.descricao != null)
                            Text(s.qualificacaoSocio!.descricao!,
                                style: TextStyle(
                                    color: textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                  )).toList()),
            ],
            if (est?.inscricoesEstaduais != null &&
                est!.inscricoesEstaduais!.isNotEmpty) ...[
              SizedBox(height: 12),
              _buildSection('Inscrição Estadual',
                  est.inscricoesEstaduais!.map((ie) {
                final ativo = ie.ativo == true;
                final cor = ativo ? success : error;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: boxBg,
                      border: Border.all(color: border),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                formatInscricaoEstadual(
                                ie.inscricaoEstadual,
                                ie.estado?.sigla,
                              ),
                                style: TextStyle(
                                    color: textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500),
                              ),
                              if (ie.estado?.sigla != null)
                                Text(
                                  '${ie.estado!.nome} (${ie.estado!.sigla})',
                                  style: TextStyle(
                                      color: textSecondary, fontSize: 11),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: cor.withAlpha(25),
                            border: Border.all(color: cor.withAlpha(80)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            (ativo ? 'Ativo' : 'Inativo').toUpperCase(),
                            style: TextStyle(
                                color: cor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList()),
            ],
            if (data.simples != null) ...[
              const SizedBox(height: 12),
              _buildSection('Simples Nacional / MEI', [
                _row('Simples Nacional',
                    data.isSimples ? 'Sim' : 'Não'),
                if (data.isSimples)
                  _row('Data Opção', data.simples!.dataOpcaoSimples),
                if (!data.isSimples &&
                    data.simples!.dataExclusaoSimples != null)
                  _row('Data Exclusão', data.simples!.dataExclusaoSimples),
                _row('MEI', data.isMei ? 'Sim' : 'Não'),
                if (data.isMei)
                  _row('Data Opção MEI', data.simples!.dataOpcaoMei),
                if (!data.isMei && data.simples!.dataExclusaoMei != null)
                  _row('Data Exclusão MEI', data.simples!.dataExclusaoMei),
              ]),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _selecionarLogo(BuildContext context) async {
    final opcao = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Logo da empresa',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0A5091))),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined,
                    color: Color(0xFF0A5091)),
                title: const Text('Escolher da galeria'),
                onTap: () => Navigator.pop(ctx, 'galeria'),
              ),
              ListTile(
                leading: const Icon(Icons.folder_outlined,
                    color: Color(0xFF0A5091)),
                title: const Text('Escolher de arquivos'),
                onTap: () => Navigator.pop(ctx, 'arquivos'),
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline,
                    color: Colors.redAccent),
                title: const Text('Remover logo',
                    style: TextStyle(color: Colors.redAccent)),
                onTap: () => Navigator.pop(ctx, 'remover'),
              ),
            ],
          ),
        ),
      ),
    );
    if (opcao == null || !context.mounted) return;
    final storage = StorageService();
    if (opcao == 'remover') {
      await storage.clearLogoPath();
      if (mounted) setState(() => _logoPath = null);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logo removida.')),
        );
      }
      return;
    }
    File? origem;
    if (opcao == 'galeria') {
      final picked = await ImagePicker()
          .pickImage(source: ImageSource.gallery, imageQuality: 95);
      if (picked != null) origem = File(picked.path);
    } else {
      final resultado = await FilePicker.pickFiles(
          type: FileType.image, allowMultiple: false);
      final caminho = resultado?.files.single.path;
      if (caminho != null) origem = File(caminho);
    }
    if (origem == null || !context.mounted) return;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final ext = origem.path.contains('.')
          ? origem.path.substring(origem.path.lastIndexOf('.'))
          : '.png';
      final destino = File('${dir.path}/logo_empresa$ext');
      await origem.copy(destino.path);
      await storage.saveLogoPath(destino.path);
      if (mounted) setState(() => _logoPath = destino.path);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Logo salva. Ela será usada na imagem e no PDF.')),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível salvar o logo.')),
        );
      }
    }
  }

  Widget _buildHeader(BuildContext context) {
    final cnpj = _cnpjFormat(data.estabelecimento?.cnpj);
    final est = data.estabelecimento;
    final badges = <Widget>[
      _badge(_statusText(est?.situacaoCadastral),
          _statusColor(est?.situacaoCadastral)),
      _badge(data.isSimples ? 'Simples' : 'Não Simples',
          data.isSimples ? primary : textSecondary),
      _badge(data.isMei ? 'MEI' : 'Não MEI',
          data.isMei ? const Color(0xFF7C3AED) : textSecondary),
      if (data.porte?.descricao != null)
        _badge(data.porte!.descricao!, textSecondary),
      if (est?.tipo != null && est!.tipo!.isNotEmpty)
        _badge(est.tipo!, primary),
    ];
    return GestureDetector(
      onTap: () => _selecionarLogo(context),
      child: Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFEFF4FB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_logoPath != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(_logoPath!),
                    width: 52,
                    height: 52,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  data.razaoSocial ?? 'Empresa Não Informada',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                cnpj,
                style: TextStyle(
                  color: highlight,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 8),
              GestureDetector(
                onTap: () => _copyToClipboard(context, cnpj, 'CNPJ'),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: highlight.withAlpha(25),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.copy_rounded,
                    size: 14,
                    color: highlight,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: badges,
          ),
        ],
      ),
      ),
    );
  }

  Widget _badge(String texto, Color cor) {
    if (texto.isEmpty) return SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: cor.withAlpha(22),
        border: Border.all(color: cor.withAlpha(110)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto.toUpperCase(),
        style: TextStyle(
          color: cor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: card,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: highlight.withAlpha(15),
              borderRadius: BorderRadius.circular(8),
              border: Border(
                left: BorderSide(color: highlight, width: 3),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            margin: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 14,
                  decoration: BoxDecoration(
                    color: highlight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    color: highlight,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _row(String label, String? value, [Widget? trailing]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(
                color: textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: trailing ??
                Text(
                  value?.isNotEmpty == true ? value! : 'Não informado',
                  style: TextStyle(
                    color: value?.isNotEmpty == true
                        ? textPrimary
                        : textMuted,
                    fontSize: 13,
                    fontWeight: value?.isNotEmpty == true
                        ? FontWeight.w500
                        : FontWeight.w400,
                    fontStyle: value?.isNotEmpty == true
                        ? FontStyle.normal
                        : FontStyle.italic,
                  ),
                ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String? status) {
    if (status == null) return SizedBox.shrink();
    final s = status.toLowerCase();
    final isAtiva = s.contains('ativa');
    final cor = isAtiva ? success : error;
    final texto = isAtiva ? 'Ativa' : status;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: cor),
        const SizedBox(width: 6),
        Text(
          texto,
          style: TextStyle(
            color: cor,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _buildShareText() {
    final est = data.estabelecimento;
    final buf = StringBuffer();
    buf.writeln('*${data.razaoSocial ?? "Sem nome"}*');
    buf.writeln('CNPJ: ${_cnpjFormat(est?.cnpj)}');
    buf.writeln('');
    buf.writeln('*Dados da Empresa*');
    buf.writeln('Fantasia: ${est?.nomeFantasia ?? "-"}');
    buf.writeln('Porte: ${data.porte?.descricao ?? "-"}');
    buf.writeln(
        'Capital Social: ${formatCapitalSocial(data.capitalSocial).isEmpty ? "-" : formatCapitalSocial(data.capitalSocial)}');
    buf.writeln('Abertura: ${est?.dataInicioAtividade ?? "-"}');
    buf.writeln('');
    buf.writeln('*Contato*');
    buf.writeln('E-mail: ${est?.email ?? "-"}');
    if (est?.ddd1 != null) {
      buf.writeln('Tel: (${est!.ddd1}) ${est.telefone1}');
    }
    buf.writeln('');
    buf.writeln('Consulta CNPJ - App');
    return buf.toString();
  }
}
