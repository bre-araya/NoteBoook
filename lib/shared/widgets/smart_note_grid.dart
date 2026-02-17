import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:intl/intl.dart';
import '../../features/notes/domain/models/note_model.dart';
import '../../core/theme/app_theme.dart';


class SmartNoteGrid extends StatefulWidget {
  final List<NoteModel> notes;
  final Function(NoteModel, int) onNoteTap;
  final Function(int) onNoteDelete;
  final bool isStaggered;
  final int crossAxisCount;
  final Future<void> Function()? onRefresh;

  const SmartNoteGrid({
    super.key,
    required this.notes,
    required this.onNoteTap,
    required this.onNoteDelete,
    this.isStaggered = true,
    this.crossAxisCount = 2,
    this.onRefresh,
  });

  @override
  State<SmartNoteGrid> createState() => _SmartNoteGridState();
}

class _SmartNoteGridState extends State<SmartNoteGrid> with TickerProviderStateMixin {
  late AnimationController _animationController;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animationController.forward();
  }

  @override
  void didUpdateWidget(SmartNoteGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.notes.length != widget.notes.length || 
        oldWidget.isStaggered != widget.isStaggered) {
      _animationController.reset();
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Beautiful color palette for notes - more vibrant and modern
  List<Color> get _noteColors => [
    const Color(0xFFFFE4E1), // Misty Rose
    const Color(0xFFE0F2F1), // Light Teal
    const Color(0xFFFFF8E1), // Light Yellow
    const Color(0xFFF3E5F5), // Light Purple
    const Color(0xFFE8F5E9), // Light Green
    const Color(0xFFE3F2FD), // Light Blue
    const Color(0xFFFFF3E0), // Light Orange
    const Color(0xFFFCE4EC), // Light Pink
    const Color(0xFFE0F7FA), // Cyan
    const Color(0xFFF1F8E9), // Lime
  ];

  Color _getNoteColor(int index) {
    return _noteColors[index % _noteColors.length];
  }

  Color _getNoteColorByContent(NoteModel note) {
    // Smart color coding based on note properties
    if (note.isLocked) return const Color(0xFFFFE0B2); // Orange for locked
    if (note.tags.contains('important') || note.tags.contains('urgent')) {
      return const Color(0xFFFFCDD2); // Red tint for important
    }
    if (note.tags.contains('work') || note.tags.contains('business')) {
      return const Color(0xFFE3F2FD); // Blue for work
    }
    if (note.tags.contains('personal')) {
      return const Color(0xFFF3E5F5); // Purple for personal
    }
    return _noteColors[note.title.length % _noteColors.length];
  }


  @override
  Widget build(BuildContext context) {
    if (widget.notes.isEmpty) {
      return _buildEmptyState();
    }

    final content = widget.isStaggered
        ? _buildStaggeredGrid()
        : _buildListView();

    if (widget.onRefresh != null) {
      return RefreshIndicator(
        onRefresh: widget.onRefresh!,
        color: Theme.of(context).primaryColor,
        backgroundColor: Colors.white,
        strokeWidth: 3,
        displacement: 40,
        child: content,
      );
    }

    return content;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.note_alt_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No notes yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to create your first note',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildStaggeredGrid() {
    return MasonryGridView.count(
      crossAxisCount: widget.crossAxisCount,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      padding: const EdgeInsets.all(16),
      itemCount: widget.notes.length,
      itemBuilder: (context, index) {
        final animation = Tween<double>(begin: 0, end: 1).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Interval(
              index * 0.05,
              1.0,
              curve: Curves.easeOutCubic,
            ),
          ),
        );
        
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            return FadeTransition(
              opacity: animation,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - animation.value)),
                child: child,
              ),
            );
          },
          child: _NoteCard(
            note: widget.notes[index],
            color: _getNoteColorByContent(widget.notes[index]),
            onTap: () => widget.onNoteTap(widget.notes[index], index),
            onDelete: () => widget.onNoteDelete(index),
            animationController: _animationController,
          ),
        );
      },
    );
  }

  Widget _buildListView() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: widget.notes.length,
      itemBuilder: (context, index) {
        final animation = Tween<double>(begin: 0, end: 1).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Interval(
              index * 0.03,
              1.0,
              curve: Curves.easeOutCubic,
            ),
          ),
        );
        
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            return FadeTransition(
              opacity: animation,
              child: Transform.translate(
                offset: Offset(-30 * (1 - animation.value), 0),
                child: child,
              ),
            );
          },
          child: _NoteListCard(
            note: widget.notes[index],
            color: _getNoteColorByContent(widget.notes[index]),
            onTap: () => widget.onNoteTap(widget.notes[index], index),
            onDelete: () => widget.onNoteDelete(index),
          ),
        );
      },
    );
  }

}

class _NoteCard extends StatefulWidget {
  final NoteModel note;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final AnimationController? animationController;

  const _NoteCard({
    required this.note,
    required this.color,
    required this.onTap,
    required this.onDelete,
    this.animationController,
  });

  @override
  State<_NoteCard> createState() => _NoteCardState();
}

class _NoteCardState extends State<_NoteCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'note_${widget.note.id}',
      child: Material(
        color: Colors.transparent,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(20),
              boxShadow: _isPressed 
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                      spreadRadius: 1,
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                      spreadRadius: 0,
                    ),
                    BoxShadow(
                      color: widget.color.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                      spreadRadius: -4,
                    ),
                  ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Image preview if available
                      if (widget.note.images.isNotEmpty)
                        _buildImagePreview(),
                      
                      // Content section
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Title row with lock icon
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    widget.note.title,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2C3E50),
                                      letterSpacing: -0.3,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (widget.note.isLocked)
                                  Container(
                                    margin: const EdgeInsets.only(left: 8),
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.lock,
                                      size: 14,
                                      color: Colors.red.shade400,
                                    ),
                                  ),
                              ],
                            ),
                            
                            const SizedBox(height: 10),
                            
                            // Content preview
                            Text(
                              widget.note.content,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                                height: 1.5,
                                letterSpacing: 0.1,
                              ),
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                            ),
                            
                            const SizedBox(height: 14),
                            
                            // Bottom info row
                            Row(
                              children: [
                                // Date with icon
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      size: 12,
                                      color: Colors.grey.shade500,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _formatDate(widget.note.createdAt),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                
                                const Spacer(),
                                
                                // Attachment indicators
                                _buildAttachmentIndicators(),
                              ],
                            ),
                            
                            // Tags chips
                            if (widget.note.tags.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: widget.note.tags.take(3).map((tag) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.7),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.8),
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        tag,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade700,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  // Delete button overlay
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: widget.onDelete,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: Colors.red.shade400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAttachmentIndicators() {
    final indicators = <Widget>[];
    
    if (widget.note.voicePath != null) {
      indicators.add(_buildIndicator(
        Icons.mic,
        Colors.red.shade400,
      ));
    }
    
    if (widget.note.images.isNotEmpty) {
      indicators.add(Padding(
        padding: EdgeInsets.only(left: indicators.isNotEmpty ? 6 : 0),
        child: _buildIndicator(
          Icons.image,
          Colors.blue.shade400,
          count: widget.note.images.length > 1 ? widget.note.images.length : null,
        ),
      ));
    }
    
    if (widget.note.tags.isNotEmpty) {
      indicators.add(Padding(
        padding: EdgeInsets.only(left: indicators.isNotEmpty ? 6 : 0),
        child: _buildIndicator(
          Icons.label,
          Colors.green.shade400,
          count: widget.note.tags.length > 1 ? widget.note.tags.length : null,
        ),
      ));
    }
    
    if (indicators.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: indicators,
    );
  }


  Widget _buildImagePreview() {
    return Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.grey.shade300,
            Colors.grey.shade400,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Center(
            child: Icon(
              Icons.image,
              size: 40,
              color: Colors.white70,
            ),
          ),
          // Gradient overlay for better text contrast if needed
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withOpacity(0.2),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          if (widget.note.images.length > 1)
            Positioned(
              top: 12,
              right: 44, // Offset to not overlap with delete button
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '+${widget.note.images.length - 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildIndicator(IconData icon, Color color, {int? count}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: color,
          ),
          if (count != null) ...[
            const SizedBox(width: 3),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return DateFormat('EEEE').format(date);
    } else if (date.year == now.year) {
      return DateFormat('MMM d').format(date);
    } else {
      return DateFormat('MMM d, yyyy').format(date);
    }
  }
}

// New List Card Widget for horizontal layout
class _NoteListCard extends StatefulWidget {
  final NoteModel note;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _NoteListCard({
    required this.note,
    required this.color,
    required this.onTap,
    required this.onDelete,
  });

  @override
  State<_NoteListCard> createState() => _NoteListCardState();
}

class _NoteListCardState extends State<_NoteListCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final hasImage = widget.note.images.isNotEmpty;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Hero(
        tag: 'note_${widget.note.id}',
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTapDown: (_) => setState(() => _isPressed = true),
            onTapUp: (_) => setState(() => _isPressed = false),
            onTapCancel: () => setState(() => _isPressed = false),
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: _isPressed 
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                        spreadRadius: 1,
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                        spreadRadius: 0,
                      ),
                    ],
                border: Border(
                  left: BorderSide(
                    color: widget.color,
                    width: 4,
                  ),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Left color bar and image thumbnail
                      if (hasImage)
                        Container(
                          width: 80,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                widget.color.withOpacity(0.8),
                                widget.color,
                              ],
                            ),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.image,
                              color: Colors.white70,
                              size: 28,
                            ),
                          ),
                        )
                      else
                        Container(
                          width: 6,
                          color: widget.color,
                        ),
                      
                      // Content
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Title row
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      widget.note.title,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF2C3E50),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (widget.note.isLocked)
                                    Container(
                                      margin: const EdgeInsets.only(left: 8),
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade50,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Icon(
                                        Icons.lock,
                                        size: 14,
                                        color: Colors.red.shade400,
                                      ),
                                    ),
                                ],
                              ),
                              
                              const SizedBox(height: 6),
                              
                              // Content preview
                              Text(
                                widget.note.content,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade600,
                                  height: 1.4,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              
                              const SizedBox(height: 10),
                              
                              // Bottom row with date and indicators
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 12,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _formatListDate(widget.note.createdAt),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade400,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  
                                  const Spacer(),
                                  
                                  // Compact indicators
                                  _buildListIndicators(),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // Delete button
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: widget.onDelete,
                          child: Container(
                            width: 48,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: Colors.red.shade300,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListIndicators() {
    final indicators = <Widget>[];
    
    if (widget.note.voicePath != null) {
      indicators.add(Icon(Icons.mic, size: 14, color: Colors.red.shade300));
    }
    
    if (widget.note.images.isNotEmpty) {
      indicators.add(Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Icon(Icons.image, size: 14, color: Colors.blue.shade300),
      ));
    }
    
    if (widget.note.tags.isNotEmpty) {
      indicators.add(Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${widget.note.tags.length}',
            style: TextStyle(
              fontSize: 10,
              color: Colors.green.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ));
    }
    
    if (indicators.isEmpty) return const SizedBox.shrink();
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: indicators,
    );
  }

  String _formatListDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m';
      }
      return '${difference.inHours}h';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return DateFormat('EEE').format(date);
    } else if (date.year == now.year) {
      return DateFormat('MMM d').format(date);
    } else {
      return DateFormat('MMM d, yyyy').format(date);
    }
  }
}
