import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../providers/cv_provider.dart';

class CVView extends StatelessWidget {
  const CVView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Professional CV'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => _generateAndDownloadPDF(context),
            tooltip: 'Download PDF',
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.pop(context),
            tooltip: 'Edit CV',
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: Consumer<CVProvider>(
        builder: (context, provider, child) {
          final user = provider.user;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header simple
                _buildSimpleHeader(user),
                const SizedBox(height: 24),

                // Professional Summary
                _buildSimpleSection(
                  title: 'PROFESSIONAL SUMMARY',
                  content: Text(
                    user.resumen,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.4,
                      fontFamily: 'Times New Roman',
                      color: Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Professional Experience
                if (user.experiencias.isNotEmpty) ...[
                  _buildSimpleSection(
                    title: 'PROFESSIONAL EXPERIENCE',
                    content: _buildSimpleExperienceContent(user.experiencias),
                  ),
                  const SizedBox(height: 20),
                ],

                // Education
                if (user.educacion.isNotEmpty) ...[
                  _buildSimpleSection(
                    title: 'EDUCATION',
                    content: _buildSimpleEducationContent(user.educacion),
                  ),
                  const SizedBox(height: 20),
                ],

                // Skills
                if (user.habilidades.isNotEmpty) ...[
                  _buildSimpleSection(
                    title: 'SKILLS',
                    content: _buildSimpleSkillsContent(user.habilidades),
                  ),
                  const SizedBox(height: 20),
                ],

                // Hobbies & Interests
                if (user.hobbies.isNotEmpty) ...[
                  _buildSimpleSection(
                    title: 'HOBBIES & INTERESTS',
                    content: _buildHobbiesContent(user.hobbies),
                  ),
                  const SizedBox(height: 20),
                ],

                // Location with Static Map
                if (user.latitud != null && user.longitud != null) ...[
                  _buildSimpleSection(
                    title: 'LOCATION',
                    content: _buildLocationContent(provider, user),
                  ),
                  const SizedBox(height: 20),
                ],

                // Contact Information
                _buildSimpleSection(
                  title: 'CONTACT INFORMATION',
                  content: _buildSimpleContactContent(user),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Método para generar y descargar PDF
  void _generateAndDownloadPDF(BuildContext context) async {
    final provider = Provider.of<CVProvider>(context, listen: false);
    final user = provider.user;

    try {
      // Crear documento PDF
      final pdf = pw.Document();

      // Agregar página al PDF
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header del PDF
                _buildPDFHeader(user),
                pw.SizedBox(height: 20),

                // Resumen Profesional
                _buildPDFSection(
                  title: 'PROFESSIONAL SUMMARY',
                  content: pw.Text(
                    user.resumen,
                    style: pw.TextStyle(
                      fontSize: 11,
                      font: pw.Font.times(),
                    ),
                  ),
                ),
                pw.SizedBox(height: 15),

                // Experiencia Profesional
                if (user.experiencias.isNotEmpty) ...[
                  _buildPDFSection(
                    title: 'PROFESSIONAL EXPERIENCE',
                    content: _buildPDFExperienceContent(user.experiencias),
                  ),
                  pw.SizedBox(height: 15),
                ],

                // Educación
                if (user.educacion.isNotEmpty) ...[
                  _buildPDFSection(
                    title: 'EDUCATION',
                    content: _buildPDFEducationContent(user.educacion),
                  ),
                  pw.SizedBox(height: 15),
                ],

                // Habilidades
                if (user.habilidades.isNotEmpty) ...[
                  _buildPDFSection(
                    title: 'SKILLS',
                    content: _buildPDFSkillsContent(user.habilidades),
                  ),
                  pw.SizedBox(height: 15),
                ],

                // Hobbies
                if (user.hobbies.isNotEmpty) ...[
                  _buildPDFSection(
                    title: 'HOBBIES & INTERESTS',
                    content: _buildPDFHobbiesContent(user.hobbies),
                  ),
                  pw.SizedBox(height: 15),
                ],

                // Información de Contacto
                _buildPDFSection(
                  title: 'CONTACT INFORMATION',
                  content: _buildPDFContactContent(user),
                ),
              ],
            );
          },
        ),
      );

      // Abrir el diálogo de impresión/PDF
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al generar PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Widgets para el PDF (mantienen los mismos estilos)

  pw.Widget _buildPDFHeader(user) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          '${user.nombre.toUpperCase()} ${user.apellido.toUpperCase()}',
          style: pw.TextStyle(
            fontSize: 18,
            fontWeight: pw.FontWeight.bold,
            font: pw.Font.times(),
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          user.titulo,
          style: pw.TextStyle(
            fontSize: 12,
            font: pw.Font.times(),
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Divider(thickness: 1, color: PdfColors.black),
      ],
    );
  }

  pw.Widget _buildPDFSection(
      {required String title, required pw.Widget content}) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            font: pw.Font.times(),
          ),
        ),
        pw.SizedBox(height: 8),
        content,
      ],
    );
  }

  pw.Widget _buildPDFExperienceContent(List<dynamic> experiencias) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: experiencias.map<pw.Widget>((exp) {
        return pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 16),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(
                    child: pw.Text(
                      exp.empresa.toUpperCase(),
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                        font: pw.Font.times(),
                      ),
                    ),
                  ),
                  pw.Text(
                    '${DateFormat('MM/yyyy').format(exp.fechaInicio)} - ${exp.esActual ? 'Present' : DateFormat('MM/yyyy').format(exp.fechaFin!)}',
                    style: pw.TextStyle(
                      fontSize: 10,
                      font: pw.Font.times(),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                exp.puesto,
                style: pw.TextStyle(
                  fontSize: 10,
                  font: pw.Font.times(),
                  fontStyle: pw.FontStyle.italic,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                exp.descripcion,
                style: pw.TextStyle(
                  fontSize: 10,
                  font: pw.Font.times(),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  pw.Widget _buildPDFEducationContent(List<dynamic> educacion) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: educacion.map<pw.Widget>((edu) {
        return pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 12),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      edu.institucion.toUpperCase(),
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                        font: pw.Font.times(),
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      edu.titulo,
                      style: pw.TextStyle(
                        fontSize: 10,
                        font: pw.Font.times(),
                      ),
                    ),
                    if (edu.campoEstudio.isNotEmpty)
                      pw.Text(
                        edu.campoEstudio,
                        style: pw.TextStyle(
                          fontSize: 10,
                          font: pw.Font.times(),
                          fontStyle: pw.FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
              pw.Text(
                '${DateFormat('yyyy').format(edu.fechaInicio)} - ${edu.esActual ? 'Present' : DateFormat('yyyy').format(edu.fechaFin!)}',
                style: pw.TextStyle(
                  fontSize: 10,
                  font: pw.Font.times(),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  pw.Widget _buildPDFSkillsContent(List<String> habilidades) {
    return pw.Wrap(
      spacing: 8,
      runSpacing: 4,
      children: habilidades.map<pw.Widget>((skill) {
        return pw.Text(
          '• $skill',
          style: pw.TextStyle(
            fontSize: 10,
            font: pw.Font.times(),
          ),
        );
      }).toList(),
    );
  }

  pw.Widget _buildPDFHobbiesContent(List<String> hobbies) {
    return pw.Wrap(
      spacing: 8,
      runSpacing: 4,
      children: hobbies.map<pw.Widget>((hobby) {
        return pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey400),
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Text(
            hobby,
            style: pw.TextStyle(
              fontSize: 10,
              font: pw.Font.times(),
            ),
          ),
        );
      }).toList(),
    );
  }

  pw.Widget _buildPDFContactContent(user) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (user.email.isNotEmpty) _buildPDFContactItem('Email:', user.email),
        if (user.telefono.isNotEmpty)
          _buildPDFContactItem('Phone:', user.telefono),
        if (user.direccion.isNotEmpty)
          _buildPDFContactItem('Address:', user.direccion),
        if (user.ciudad.isNotEmpty || user.pais.isNotEmpty)
          _buildPDFContactItem(
            'Location:',
            '${user.ciudad}${user.ciudad.isNotEmpty && user.pais.isNotEmpty ? ', ' : ''}${user.pais}',
          ),
      ],
    );
  }

  pw.Widget _buildPDFContactItem(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 80,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                font: pw.Font.times(),
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 10,
                font: pw.Font.times(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Los métodos originales para la vista en pantalla se mantienen igual...
  Widget _buildSimpleHeader(user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${user.nombre.toUpperCase()} ${user.apellido.toUpperCase()}',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Times New Roman',
            color: Colors.black,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          user.titulo,
          style: const TextStyle(
            fontSize: 12,
            fontFamily: 'Times New Roman',
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 1,
          color: Colors.black,
          width: double.infinity,
        ),
      ],
    );
  }

  Widget _buildSimpleSection({required String title, required Widget content}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            fontFamily: 'Times New Roman',
            color: Colors.black,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        content,
      ],
    );
  }

  Widget _buildSimpleExperienceContent(experiencias) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: experiencias.map<Widget>((exp) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      exp.empresa.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Times New Roman',
                        color: Colors.black,
                      ),
                    ),
                  ),
                  Text(
                    '${DateFormat('MM/yyyy').format(exp.fechaInicio)} - ${exp.esActual ? 'Present' : DateFormat('MM/yyyy').format(exp.fechaFin!)}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontFamily: 'Times New Roman',
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                exp.puesto,
                style: const TextStyle(
                  fontSize: 10,
                  fontFamily: 'Times New Roman',
                  color: Colors.black87,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                exp.descripcion,
                style: const TextStyle(
                  fontSize: 10,
                  height: 1.3,
                  fontFamily: 'Times New Roman',
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSimpleEducationContent(educacion) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: educacion.map<Widget>((edu) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      edu.institucion.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Times New Roman',
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      edu.titulo,
                      style: const TextStyle(
                        fontSize: 10,
                        fontFamily: 'Times New Roman',
                        color: Colors.black87,
                      ),
                    ),
                    if (edu.campoEstudio.isNotEmpty)
                      Text(
                        edu.campoEstudio,
                        style: const TextStyle(
                          fontSize: 10,
                          fontFamily: 'Times New Roman',
                          color: Colors.black87,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                '${DateFormat('yyyy').format(edu.fechaInicio)} - ${edu.esActual ? 'Present' : DateFormat('yyyy').format(edu.fechaFin!)}',
                style: const TextStyle(
                  fontSize: 10,
                  fontFamily: 'Times New Roman',
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSimpleSkillsContent(habilidades) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: habilidades.map<Widget>((skill) {
        return Text(
          '• $skill',
          style: const TextStyle(
            fontSize: 10,
            fontFamily: 'Times New Roman',
            color: Colors.black87,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHobbiesContent(List<String> hobbies) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: hobbies.map<Widget>((hobby) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            border: Border.all(color: Colors.grey[400]!),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            hobby,
            style: const TextStyle(
              fontSize: 10,
              fontFamily: 'Times New Roman',
              color: Colors.black87,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLocationContent(CVProvider provider, user) {
    final staticMapUrl = provider.getStaticMapUrl(width: 400, height: 200);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (user.direccion.isNotEmpty)
          Text(
            user.direccion,
            style: const TextStyle(
              fontSize: 11,
              fontFamily: 'Times New Roman',
              color: Colors.black87,
            ),
          ),
        if (user.ciudad.isNotEmpty || user.pais.isNotEmpty)
          Text(
            '${user.ciudad}${user.ciudad.isNotEmpty && user.pais.isNotEmpty ? ', ' : ''}${user.pais}',
            style: const TextStyle(
              fontSize: 11,
              fontFamily: 'Times New Roman',
              color: Colors.black87,
            ),
          ),
        if (user.latitud != null && user.longitud != null)
          Text(
            'Coordinates: ${user.latitud!.toStringAsFixed(4)}, ${user.longitud!.toStringAsFixed(4)}',
            style: const TextStyle(
              fontSize: 10,
              fontFamily: 'Times New Roman',
              color: Colors.black54,
              fontStyle: FontStyle.italic,
            ),
          ),
        const SizedBox(height: 8),
        if (staticMapUrl.isNotEmpty)
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[400]!),
              borderRadius: BorderRadius.circular(4),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(
                staticMapUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: Icon(
                        Icons.location_on,
                        color: Colors.grey,
                        size: 40,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSimpleContactContent(user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (user.email.isNotEmpty)
          _buildSimpleContactItem('Email:', user.email),
        if (user.telefono.isNotEmpty)
          _buildSimpleContactItem('Phone:', user.telefono),
        if (user.direccion.isNotEmpty)
          _buildSimpleContactItem('Address:', user.direccion),
        if (user.ciudad.isNotEmpty || user.pais.isNotEmpty)
          _buildSimpleContactItem(
            'Location:',
            '${user.ciudad}${user.ciudad.isNotEmpty && user.pais.isNotEmpty ? ', ' : ''}${user.pais}',
          ),
      ],
    );
  }

  Widget _buildSimpleContactItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                fontFamily: 'Times New Roman',
                color: Colors.black,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 10,
                fontFamily: 'Times New Roman',
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
