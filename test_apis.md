# API Testing Documentation

## 🧪 **TESTING PHASE 3 COMMENTS & PERSONAL TASKS**

### **Backend Status**: ✅ Running on http://localhost:8080

---

## **1. Personal Tasks API Tests**

### **Create Personal Task** (No Project Required)
```bash
curl -X POST http://localhost:8080/api/tasks \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "title": "Personal Task Test",
    "description": "This is a personal task without a project",
    "priority": "MITTEL",
    "status": "TODO",
    "dueDate": "2025-06-30",
    "project": null
  }'
```

### **Get All Personal Tasks**
```bash
curl -X GET http://localhost:8080/api/tasks/personal \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### **Get All Tasks** (Should include both project and personal tasks)
```bash
curl -X GET http://localhost:8080/api/tasks \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## **2. Comments API Tests**

### **Add Comment to Task**
```bash
curl -X POST http://localhost:8080/api/comments/task/1 \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "content": "This is my first comment on this task!"
  }'
```

### **Get Comments for Task**
```bash
curl -X GET http://localhost:8080/api/comments/task/1 \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### **Get Comment Count for Task**
```bash
curl -X GET http://localhost:8080/api/comments/task/1/count
```

### **Update Comment**
```bash
curl -X PUT http://localhost:8080/api/comments/1 \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "content": "Updated comment content!"
  }'
```

### **Delete Comment**
```bash
curl -X DELETE http://localhost:8080/api/comments/1 \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## **3. Expected Results**

### **✅ Personal Tasks Should:**
- Create successfully without requiring a project
- Show `"project": null` in response
- Be retrievable via `/api/tasks/personal` endpoint
- Support all task operations (assign, dependencies, comments)

### **✅ Comments Should:**
- Create with user attribution and timestamps
- Show `canEdit` and `canDelete` permissions correctly
- Include `isRecent` flag for new comments
- Update `commentCount` on parent task

### **✅ Frontend Integration Should:**
- Show personal tasks with purple "Personal" badge
- Display comment count on task cards
- Open task detail dialog with comments section
- Allow creating personal tasks via "Add Personal Task" button

---

## **4. Test Sequence**

1. **Start Backend**: `./gradlew bootRun` ✅
2. **Start Frontend**: `flutter run -d chrome --web-port 3000` ✅
3. **Login/Register** a test user ✅
4. **Test Personal Tasks**:
   - Click "Personal Task" button (person icon)
   - Create a personal task
   - Verify it shows with purple "Personal" badge
5. **Test Comments**:
   - Click comment icon on any task
   - Add a comment
   - Verify comment appears with user info
   - Test edit/delete if you're the author

---

## **5. Database Schema Changes**

### **Tasks Table Updated**:
```sql
ALTER TABLE tasks ALTER COLUMN project_id DROP NOT NULL;
-- project_id is now nullable for personal tasks
```

### **Comments Table Created**:
```sql
CREATE TABLE comments (
    id BIGSERIAL PRIMARY KEY,
    content VARCHAR(1000) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    task_id BIGINT NOT NULL REFERENCES tasks(id),
    author_id BIGINT NOT NULL REFERENCES users(id)
);
```

---

## **🎯 Success Criteria**

- [ ] Personal tasks create without project
- [ ] Comments CRUD operations work
- [ ] Frontend shows comment counts
- [ ] Task detail dialog displays comments
- [ ] Personal task button creates tasks
- [ ] All existing functionality still works 