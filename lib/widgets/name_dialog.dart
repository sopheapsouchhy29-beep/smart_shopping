import 'package:flutter/material.dart';


class NameDialog extends StatefulWidget {
  final String title;
  final String startText;

  const NameDialog({super.key, required this.title, this.startText = ''});

  @override
  State<NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<NameDialog> {
  final TextEditingController nameController = TextEditingController();
  String errorText = '';

  @override
  void initState() {
    super.initState();
    nameController.text = widget.startText;
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  void save() {
    if (nameController.text.trim() == '') {
      setState(() {
        errorText = 'Name cannot be empty';
      });
      return;
    }
    Navigator.pop(context, nameController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: nameController,
        autofocus: true,
        decoration: InputDecoration(
          labelText: 'Name (example: Saturday market)',
          errorText: errorText == '' ? null : errorText,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: save, child: const Text('Save')),
      ],
    );
  }
}
