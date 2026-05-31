import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/plan_item.dart';
import '../providers/plan_provider.dart';

class AddPlanScreen extends StatefulWidget {
  final String weekKey;
  final List<PlanItem> existingItems;
  final PlanItem? editItem;

  const AddPlanScreen({
    super.key,
    required this.weekKey,
    required this.existingItems,
    this.editItem,
  });

  @override
  State<AddPlanScreen> createState() => _AddPlanScreenState();
}

class _AddPlanScreenState extends State<AddPlanScreen> {
  final _titleController = TextEditingController();
  int _priority = 1;
  int _score = 10;
  bool _isEdit = false;

  @override
  void initState() {
    super.initState();
    _isEdit = widget.editItem != null;
    if (_isEdit) {
      _titleController.text = widget.editItem!.title;
      _priority = widget.editItem!.priority;
      _score = widget.editItem!.score;
    } else {
      // 자동 우선순위: 기존 항목 수 + 1
      _priority = widget.existingItems.length + 1;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF333333)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEdit ? '계획 수정' : '계획 추가',
          style: const TextStyle(
            color: Color(0xFF333333),
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              '저장',
              style: TextStyle(
                color: Color(0xFF4A90D9),
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 계획 내용
            const Text(
              '계획 내용',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF888888),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              autofocus: true,
              maxLength: 50,
              decoration: InputDecoration(
                hintText: '이번 주 계획을 입력하세요',
                hintStyle: const TextStyle(color: Color(0xFFCCCCCC)),
                filled: true,
                fillColor: const Color(0xFFF8F8F8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFF4A90D9)),
                ),
                counterStyle: const TextStyle(color: Color(0xFFAAAAAA)),
              ),
            ),
            const SizedBox(height: 24),

            // 우선순위
            const Text(
              '우선순위',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF888888),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 10,
                itemBuilder: (context, index) {
                  final num = index + 1;
                  final isSelected = _priority == num;
                  return GestureDetector(
                    onTap: () => setState(() => _priority = num),
                    child: Container(
                      width: 40,
                      height: 40,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF4A90D9)
                            : const Color(0xFFF0F0F0),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$num',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : const Color(0xFF888888),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // 점수 설정
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '점수',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF888888),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F4FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$_score점',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4A90D9),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: const Color(0xFF4A90D9),
                inactiveTrackColor: const Color(0xFFE0E0E0),
                thumbColor: const Color(0xFF4A90D9),
                overlayColor: const Color(0x294A90D9),
                trackHeight: 4,
              ),
              child: Slider(
                value: _score.toDouble(),
                min: 1,
                max: 100,
                divisions: 99,
                onChanged: (val) => setState(() => _score = val.round()),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('1점', style: TextStyle(fontSize: 11, color: Color(0xFFAAAAAA))),
                Text('100점', style: TextStyle(fontSize: 11, color: Color(0xFFAAAAAA))),
              ],
            ),
            const SizedBox(height: 40),

            // 저장 버튼
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A90D9),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _isEdit ? '수정 완료' : '계획 추가',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('계획 내용을 입력해주세요')),
      );
      return;
    }

    final provider = context.read<PlanProvider>();

    if (_isEdit) {
      final updatedItem = PlanItem(
        id: widget.editItem!.id,
        title: title,
        priority: _priority,
        score: _score,
        isCompleted: widget.editItem!.isCompleted,
      );
      provider.updatePlanItem(widget.weekKey, updatedItem);
    } else {
      final newItem = PlanItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        priority: _priority,
        score: _score,
      );
      provider.addPlanItem(widget.weekKey, newItem);
    }

    Navigator.pop(context);
  }
}
