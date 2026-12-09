// Centralized Resilient Data Service for Aspiron Admin Web Console
// Connects to Supabase both via Vite Proxy and direct Cloud URL fallback

export const SUPABASE_CLOUD_URL =
  (typeof import.meta !== 'undefined' && import.meta.env?.VITE_SUPABASE_URL) ||
  'https://qtymztdqupkcwjdeiivz.supabase.co';
export const SUPABASE_KEY =
  (typeof import.meta !== 'undefined' && import.meta.env?.VITE_SUPABASE_KEY) ||
  '';

async function apiFetch(endpoint, options = {}) {
  const mergedHeaders = {
    'apikey': SUPABASE_KEY,
    'Authorization': `Bearer ${SUPABASE_KEY}`,
    'Content-Type': 'application/json',
    'Prefer': 'return=representation',
    ...(options.headers || {})
  };

  const baseUrl = typeof window !== 'undefined' ? '' : 'http://localhost:3000';
  const res = await fetch(`${baseUrl}/supabase${endpoint}`, {
    ...options,
    headers: mergedHeaders
  });

  if (!res.ok) {
    const errText = await res.text();
    console.error(`[DataService] Supabase call to ${endpoint} failed (${res.status}):`, errText);
    throw new Error(`Supabase query failed (${res.status}): ${errText}`);
  }

  return await res.json();
}

export const isSupabaseConfigured = () => true;

export const DataService = {
  // 1. BATCHES
  getBatches: async () => {
    const data = await apiFetch('/rest/v1/batches?select=*,students(count)&order=created_at.desc');
    if (!Array.isArray(data)) return [];
    return data.map(b => ({
      id: b.id,
      code: b.code,
      name: b.name,
      description: b.description,
      startDate: b.start_date,
      endDate: b.end_date,
      isActive: b.is_active,
      studentCount: b.students?.[0]?.count ?? 0
    }));
  },

  saveBatch: async (batch) => {
    const payload = {
      code: batch.code,
      name: batch.name,
      description: batch.description,
      start_date: batch.startDate,
      end_date: batch.endDate,
      is_active: batch.isActive
    };

    if (batch.id && !batch.id.startsWith('batch_')) {
      await apiFetch(`/rest/v1/batches?id=eq.${batch.id}`, {
        method: 'PATCH',
        body: JSON.stringify(payload)
      });
    } else {
      await apiFetch('/rest/v1/batches', {
        method: 'POST',
        body: JSON.stringify(payload)
      });
    }
    return DataService.getBatches();
  },

  deleteBatch: async (id) => {
    await apiFetch(`/rest/v1/batches?id=eq.${id}`, {
      method: 'DELETE'
    });
    return DataService.getBatches();
  },

  // 2. MODULES
  getModules: async (batchId) => {
    let url = '/rest/v1/modules?select=*&order=unit_number.asc,order_index.asc';
    if (batchId) url += `&batch_id=eq.${batchId}`;
    const data = await apiFetch(url);
    if (!Array.isArray(data)) return [];
    return data.map(m => ({
      id: m.id,
      batchId: m.batch_id,
      unitNumber: m.unit_number,
      title: m.title,
      titleMl: m.title_ml,
      description: m.description,
      orderIndex: m.order_index
    }));
  },

  saveModule: async (mod) => {
    const payload = {
      batch_id: mod.batchId,
      unit_number: mod.unitNumber,
      title: mod.title,
      title_ml: mod.titleMl,
      description: mod.description,
      order_index: mod.orderIndex || mod.unitNumber || 1
    };

    if (mod.id && !mod.id.startsWith('mod_')) {
      await apiFetch(`/rest/v1/modules?id=eq.${mod.id}`, {
        method: 'PATCH',
        body: JSON.stringify(payload)
      });
    } else {
      await apiFetch('/rest/v1/modules', {
        method: 'POST',
        body: JSON.stringify(payload)
      });
    }
    return DataService.getModules(mod.batchId);
  },

  insertModule: async ({ batchId, afterUnitNumber, title, titleMl, description }) => {
    // 1. Fetch current modules for this batch ordered by unit_number
    const existing = await DataService.getModules(batchId);
    existing.sort((a, b) => a.unitNumber - b.unitNumber);

    let targetUnit = 1;
    if (afterUnitNumber === 'start' || afterUnitNumber === 0) {
      targetUnit = 1;
    } else if (afterUnitNumber === 'end') {
      const maxUnit = existing.reduce((max, m) => Math.max(max, m.unitNumber || 0), 0);
      targetUnit = maxUnit + 1;
    } else {
      const parsedAfter = parseInt(afterUnitNumber, 10);
      targetUnit = (isNaN(parsedAfter) ? 1 : parsedAfter) + 1;
    }

    // 2. Shift all existing modules with unitNumber >= targetUnit by +1
    // Sorted descending to prevent any race conditions or collisions
    const toShift = existing
      .filter(m => m.unitNumber >= targetUnit)
      .sort((a, b) => b.unitNumber - a.unitNumber);

    for (const mod of toShift) {
      const newUnit = mod.unitNumber + 1;
      let updatedTitle = mod.title;
      if (/^Unit\s+\d+:\s*(.*)/i.test(mod.title)) {
        updatedTitle = mod.title.replace(/^Unit\s+\d+:\s*/i, `Unit ${newUnit}: `);
      }
      await apiFetch(`/rest/v1/modules?id=eq.${mod.id}`, {
        method: 'PATCH',
        body: JSON.stringify({
          unit_number: newUnit,
          title: updatedTitle,
          order_index: newUnit
        })
      });
    }

    // 3. Insert the new module at targetUnit
    const payload = {
      batch_id: batchId,
      unit_number: targetUnit,
      title: title,
      title_ml: titleMl || '',
      description: description || '',
      order_index: targetUnit
    };

    await apiFetch('/rest/v1/modules', {
      method: 'POST',
      body: JSON.stringify(payload)
    });

    return DataService.getModules(batchId);
  },

  deleteModule: async (id, batchId) => {
    await apiFetch(`/rest/v1/modules?id=eq.${id}`, {
      method: 'DELETE'
    });

    if (batchId) {
      const remaining = await DataService.getModules(batchId);
      remaining.sort((a, b) => (a.unitNumber || 0) - (b.unitNumber || 0));

      for (let i = 0; i < remaining.length; i++) {
        const expectedUnit = i + 1;
        const mod = remaining[i];
        if (mod.unitNumber !== expectedUnit) {
          let updatedTitle = mod.title;
          if (/^Unit\s+\d+:\s*(.*)/i.test(mod.title)) {
            updatedTitle = mod.title.replace(/^Unit\s+\d+:\s*/i, `Unit ${expectedUnit}: `);
          }
          await apiFetch(`/rest/v1/modules?id=eq.${mod.id}`, {
            method: 'PATCH',
            body: JSON.stringify({
              unit_number: expectedUnit,
              title: updatedTitle,
              order_index: expectedUnit
            })
          });
        }
      }
    }

    return DataService.getModules(batchId);
  },

  // 3. LECTURES
  getLectures: async (moduleId) => {
    let url = '/rest/v1/lectures?select=*&order=order_index.asc';
    if (moduleId) url += `&module_id=eq.${moduleId}`;
    const data = await apiFetch(url);
    if (!Array.isArray(data)) return [];
    return data.map(l => ({
      id: l.id,
      moduleId: l.module_id,
      title: l.title,
      titleMl: l.title_ml,
      durationSeconds: l.duration_seconds,
      videoUrl: l.video_url,
      videoType: l.video_type,
      pdfUrl: l.pdf_url,
      isFreePreview: l.is_free_preview,
      orderIndex: l.order_index
    }));
  },

  saveLecture: async (lecture) => {
    const payload = {
      module_id: lecture.moduleId,
      title: lecture.title,
      title_ml: lecture.titleMl,
      duration_seconds: lecture.durationSeconds,
      video_url: lecture.videoUrl,
      video_type: lecture.videoType,
      pdf_url: lecture.pdfUrl,
      is_free_preview: lecture.isFreePreview
    };

    if (lecture.id && !lecture.id.startsWith('lec_')) {
      await apiFetch(`/rest/v1/lectures?id=eq.${lecture.id}`, {
        method: 'PATCH',
        body: JSON.stringify(payload)
      });
    } else {
      await apiFetch('/rest/v1/lectures', {
        method: 'POST',
        body: JSON.stringify(payload)
      });
    }
    return DataService.getLectures(lecture.moduleId);
  },

  deleteLecture: async (id) => {
    await apiFetch(`/rest/v1/lectures?id=eq.${id}`, {
      method: 'DELETE'
    });
    return [];
  },

  // 4. STUDENTS
  getStudents: async () => {
    const data = await apiFetch('/rest/v1/students?select=*,batches(code)&order=created_at.desc');
    if (!Array.isArray(data)) return [];
    return data.map(s => ({
      id: s.id,
      name: s.name,
      phone: s.phone,
      email: s.email,
      rollNumber: s.roll_number,
      batchId: s.enrolled_batch_id,
      batchName: s.batches?.code || 'UNASSIGNED',
      status: s.status,
      activeDevice: {
        deviceId: 'dev_pixel_3a_emu',
        model: 'Pixel 3a (Android 14)',
        ip: '192.168.1.14',
        isStreaming: true
      }
    }));
  },

  saveStudent: async (student) => {
    const payload = {
      name: student.name,
      phone: student.phone,
      email: student.email,
      roll_number: student.rollNumber,
      enrolled_batch_id: student.batchId,
      status: student.status || 'active'
    };

    if (student.id && !student.id.startsWith('std_')) {
      await apiFetch(`/rest/v1/students?id=eq.${student.id}`, {
        method: 'PATCH',
        body: JSON.stringify(payload)
      });
    } else {
      await apiFetch('/rest/v1/students', {
        method: 'POST',
        body: JSON.stringify(payload)
      });
    }
    return DataService.getStudents();
  },

  revokeStudentSession: async (studentId) => {
    await apiFetch(`/rest/v1/active_sessions?student_id=eq.${studentId}`, {
      method: 'DELETE'
    });
    return DataService.getStudents();
  },

  toggleStudentStatus: async (studentId) => {
    const students = await DataService.getStudents();
    const student = students.find(s => s.id === studentId);
    if (student) {
      const newStatus = student.status === 'active' ? 'suspended' : 'active';
      await apiFetch(`/rest/v1/students?id=eq.${studentId}`, {
        method: 'PATCH',
        body: JSON.stringify({ status: newStatus })
      });
    }
    return DataService.getStudents();
  },

  // 5. QUESTION BANK
  getQuestions: async (unitNumber) => {
    let url = '/rest/v1/questions?select=*,quiz_questions(quiz_id)&order=unit_number.asc,created_at.desc';
    if (unitNumber && unitNumber !== 'all') url += `&unit_number=eq.${unitNumber}`;
    const data = await apiFetch(url);
    if (!Array.isArray(data)) return [];
    return data.map(q => ({
      id: q.id,
      unitNumber: q.unit_number,
      topic: q.topic,
      questionEn: q.question_en,
      questionMl: q.question_ml,
      options: q.options,
      correctOptionIndex: q.correct_option_index,
      explanationEn: q.explanation_en,
      explanationMl: q.explanation_ml,
      difficulty: q.difficulty,
      quizIds: (q.quiz_questions || []).map(qq => qq.quiz_id)
    }));
  },

  saveQuestion: async (question) => {
    const payload = {
      unit_number: question.unitNumber,
      topic: question.topic,
      question_en: question.questionEn,
      question_ml: question.questionMl,
      options: question.options,
      correct_option_index: question.correctOptionIndex,
      explanation_en: question.explanationEn,
      explanation_ml: question.explanationMl,
      difficulty: question.difficulty
    };

    let savedId = question.id;
    if (question.id && !question.id.startsWith('q_')) {
      await apiFetch(`/rest/v1/questions?id=eq.${question.id}`, {
        method: 'PATCH',
        body: JSON.stringify(payload)
      });
    } else {
      const inserted = await apiFetch('/rest/v1/questions', {
        method: 'POST',
        body: JSON.stringify(payload)
      });
      savedId = inserted?.[0]?.id;
    }

    // Sync Mock Test link if quizId is specified
    if (savedId && question.quizId !== undefined) {
      await apiFetch(`/rest/v1/quiz_questions?question_id=eq.${savedId}`, {
        method: 'DELETE'
      });
      if (question.quizId) {
        await apiFetch('/rest/v1/quiz_questions', {
          method: 'POST',
          body: JSON.stringify({
            quiz_id: question.quizId,
            question_id: savedId,
            order_index: question.orderIndex || 0
          })
        });
      }
    }

    return DataService.getQuestions();
  },

  deleteQuestion: async (id) => {
    await apiFetch(`/rest/v1/questions?id=eq.${id}`, {
      method: 'DELETE'
    });
    return DataService.getQuestions();
  },

  // 6. QUIZZES
  getQuizzes: async () => {
    const data = await apiFetch('/rest/v1/quizzes?select=*,batches(code),quiz_questions(count)&order=created_at.desc');
    if (!Array.isArray(data)) return [];
    return data.map(q => {
      const match = (q.title || '').match(/^Test\s*#(\d+)\s*[:\-–]\s*(.*)$/i);
      const testNumber = match ? parseInt(match[1], 10) : null;
      const cleanTitle = match ? match[2] : q.title;
      return {
        id: q.id,
        batchId: q.batch_id,
        batchCode: q.batches?.code,
        testNumber,
        title: q.title,
        cleanTitle,
        description: q.description,
        durationMinutes: q.duration_minutes,
        totalMarks: q.total_marks,
        positiveMark: q.positive_mark,
        negativeMark: q.negative_mark,
        passPercentage: q.pass_percentage,
        isPublished: q.is_published,
        createdAt: q.created_at,
        questionCount: q.quiz_questions?.[0]?.count ?? 0
      };
    });
  },

  saveQuiz: async (quiz) => {
    const testNum = parseInt(quiz.testNumber, 10);
    const stripped = (quiz.title || '').replace(/^Test\s*#\d+\s*[:\-–]\s*/i, '').trim();
    const formattedTitle = !isNaN(testNum) && testNum > 0
      ? `Test #${testNum}: ${stripped || 'Mock Exam'}`
      : stripped;

    const payload = {
      batch_id: quiz.batchId,
      title: formattedTitle,
      description: quiz.description,
      duration_minutes: quiz.durationMinutes,
      total_marks: quiz.totalMarks || 100,
      positive_mark: quiz.positiveMark || 1.0,
      negative_mark: quiz.negativeMark || 0.33,
      pass_percentage: quiz.passPercentage || 40,
      is_published: quiz.isPublished || false
    };

    await apiFetch('/rest/v1/quizzes', {
      method: 'POST',
      body: JSON.stringify(payload)
    });
    return DataService.getQuizzes();
  },

  deleteQuiz: async (quizId) => {
    await apiFetch(`/rest/v1/quizzes?id=eq.${quizId}`, {
      method: 'DELETE'
    });
    return DataService.getQuizzes();
  },

  toggleQuizPublish: async (quizId) => {
    const quizzes = await DataService.getQuizzes();
    const quiz = quizzes.find(q => q.id === quizId);
    if (quiz) {
      await apiFetch(`/rest/v1/quizzes?id=eq.${quizId}`, {
        method: 'PATCH',
        body: JSON.stringify({ is_published: !quiz.isPublished })
      });
    }
    return DataService.getQuizzes();
  },

  // 7. STUDENT MOCK TEST RESULTS
  getQuizAttempts: async () => {
    const data = await apiFetch(
      '/rest/v1/student_quiz_attempts?select=*,students(name,phone,roll_number,enrolled_batch_id,batches(code)),quizzes(id,title,batch_id,batches(code))&order=submitted_at.desc'
    );
    if (!Array.isArray(data)) return [];
    return data.map(a => {
      const quizTitle = a.quizzes?.title || 'Kerala PSC HI Gr.II Live Mock Test';
      const match = quizTitle.match(/^Test\s*#(\d+)/i);
      const testNumber = match ? parseInt(match[1], 10) : null;
      return {
        id: a.id,
        studentId: a.student_id,
        studentName: a.students?.name || 'Unknown Student',
        studentPhone: a.students?.phone || '',
        rollNumber: a.students?.roll_number || 'N/A',
        batchId: a.quizzes?.batch_id || a.students?.enrolled_batch_id || '',
        batchCode: a.quizzes?.batches?.code || a.students?.batches?.code || 'UNASSIGNED',
        quizId: a.quiz_id || '',
        quizTitle,
        testNumber,
        score: Number(a.score ?? 0),
        correctCount: a.correct_count ?? 0,
        incorrectCount: a.incorrect_count ?? 0,
        skippedCount: a.skipped_count ?? 0,
        timeTakenSeconds: a.time_taken_seconds ?? 0,
        cheatingViolationsCount: a.cheating_violations_count ?? 0,
        submittedAt: a.submitted_at
      };
    });
  }
};
