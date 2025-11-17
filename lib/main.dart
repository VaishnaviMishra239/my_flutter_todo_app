import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const AdvancedToDoApp());
}

class AdvancedToDoApp extends StatelessWidget {
  const AdvancedToDoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AdvancedToDoHome(),
    );
  }
}

class AdvancedToDoHome extends StatefulWidget {
  @override
  State<AdvancedToDoHome> createState() => _AdvancedToDoHomeState();
}

class _AdvancedToDoHomeState extends State<AdvancedToDoHome> {
  final List<Map<String, dynamic>> _tasks = [];
  final TextEditingController _controller = TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  // pick date
  Future<void> pickDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2050),
      initialDate: DateTime.now(),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // pick time
  Future<void> pickTime() async {
    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        selectedTime = time;
      });
    }
  }

  void _addTask() {
    if (_controller.text.trim().isEmpty || selectedDate == null || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter task, date & time!")),
      );
      return;
    }

    // convert TimeOfDay to DateTime
    final dt = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    setState(() {
      _tasks.add({
        "title": _controller.text.trim(),
        "isDone": false,
        "datetime": dt,
      });
    });

    _controller.clear();
    selectedDate = null;
    selectedTime = null;
  }

  void _toggleTask(int index) {
    setState(() {
      _tasks[index]["isDone"] = !_tasks[index]["isDone"];
    });
  }

  void _deleteTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Gradient background
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(255, 182, 136, 231), Color.fromARGB(255, 159, 189, 241)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  "My Tasks",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              // Input area
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    // Updated WHITE TextField
                    TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.black),
                      decoration: InputDecoration(
                        hintText: "Enter task...",
                        hintStyle: const TextStyle(color: Colors.black45),
                        filled: true,
                        fillColor: Colors.white, // ← WHITE background
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        
                        // UPDATED WHITE Date button
                        ElevatedButton.icon(
                          onPressed: pickDate,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,   // ← WHITE
                            foregroundColor: Colors.black,    // text/icon black
                          ),
                          icon: const Icon(Icons.calendar_today),
                          label: Text(
                            selectedDate == null
                                ? "Pick Date"
                                : DateFormat('dd MMM yyyy').format(selectedDate!),
                          ),
                        ),

                        // UPDATED WHITE Time button
                        ElevatedButton.icon(
                          onPressed: pickTime,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,   // ← WHITE
                            foregroundColor: Colors.black,    // text/icon black
                          ),
                          icon: const Icon(Icons.access_time),
                          label: Text(
                            selectedTime == null
                                ? "Pick Time"
                                : selectedTime!.format(context),
                          ),
                        ),

                        ElevatedButton(
                          onPressed: _addTask,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                          ),
                          child: const Text(
                            "Add",
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Task List
              Expanded(
                child: _tasks.isEmpty
                    ? const Center(
                        child: Text(
                          "No tasks yet!",
                          style: TextStyle(color: Colors.white70, fontSize: 18),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _tasks.length,
                        itemBuilder: (context, index) {
                          final task = _tasks[index];
                          final dt = task["datetime"];
                          final formattedDT =
                              DateFormat('dd MMM, yyyy – hh:mm a').format(dt);

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: task["isDone"]
                                  ? Colors.green.withOpacity(0.3)
                                  : Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading: Checkbox(
                                value: task["isDone"],
                                onChanged: (v) => _toggleTask(index),
                              ),
                              title: Text(
                                task["title"],
                                style: TextStyle(
                                  fontSize: 18,
                                  decoration: task["isDone"]
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              subtitle: Text(
                                formattedDT,
                                style: const TextStyle(color: Colors.black54),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteTask(index),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
