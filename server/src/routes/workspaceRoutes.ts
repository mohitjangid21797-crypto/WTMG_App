import type { FastifyInstance } from 'fastify';
import type { ServerConfig } from '../config.ts';
import type { SqlClient } from '../db/database.ts';
import {
  authenticateBearerToken,
  getAllUsers,
  getGroupDetails,
  loadListsForVisibility,
  loadProjectsForVisibility,
  loadTasksForVisibility,
  recordAuditLog,
} from '../db/queries.ts';
import {
  canViewListServer,
  canViewProjectServer,
  canViewTaskServer,
  findForbiddenPrivilegeFields,
  serializeUserForClient,
} from '../policy/rolePolicy.ts';
import { generateId } from '../security/crypto.ts';

export function registerWorkspaceRoutes(
  app: FastifyInstance,
  db: SqlClient,
  config: ServerConfig,
): void {
  // GET /api/workspace/sync — returns only data visible to authenticated, verified, approved user
  app.get('/api/workspace/sync', async (request, reply) => {
    const auth = await authenticateBearerToken(db, config, request.headers.authorization);
    if (!auth.ok) {
      return reply.code(auth.statusCode).send({ code: auth.code, message: auth.message });
    }
    const viewer = auth.context.user;
    const allUsers = await getAllUsers(db);
    const activeUsers = allUsers.filter(
      (u) => u.accountStatus === 'active' && u.emailVerified && u.approvalStatus === 'approved',
    );
    const usersById = new Map(activeUsers.map((u) => [u.id, u]));

    const projects = await loadProjectsForVisibility(db);
    const visibleProjects = projects.filter((p) => canViewProjectServer(p, viewer));
    const projectsById = new Map(projects.map((p) => [p.id, p]));

    const lists = await loadListsForVisibility(db);
    const visibleLists = lists.filter((l) => canViewListServer(l, viewer, usersById, projectsById));
    const listsById = new Map(lists.map((l) => [l.id, l]));

    const tasks = await loadTasksForVisibility(db);
    const visibleTasks = tasks.filter((t) =>
      canViewTaskServer(t, viewer, listsById, usersById, projectsById),
    );

    const categories = await db.query(`SELECT * FROM categories ORDER BY name ASC`);
    const groupDetails = await getGroupDetails(db);

    return reply.send({
      currentUser: serializeUserForClient(viewer, config),
      groupDetails,
      users: activeUsers.map((u) => serializeUserForClient(u, config)),
      categories,
      projects: visibleProjects,
      lists: visibleLists,
      tasks: visibleTasks,
    });
  });

  // PATCH /api/workspace/profile — self-service displayName & researchFocus ONLY (rejects privilege/status changes)
  app.patch('/api/workspace/profile', async (request, reply) => {
    const auth = await authenticateBearerToken(db, config, request.headers.authorization);
    if (!auth.ok) {
      return reply.code(auth.statusCode).send({ code: auth.code, message: auth.message });
    }
    const body = (request.body ?? {}) as Record<string, unknown>;
    const forbidden = findForbiddenPrivilegeFields(body);
    if (forbidden.length > 0) {
      await recordAuditLog(db, {
        actorUserId: auth.context.user.id,
        targetUserId: auth.context.user.id,
        eventType: 'privileged_field_rejected',
        details: { route: '/api/workspace/profile', fields: forbidden },
      });
      return reply.code(400).send({
        code: 'PRIVILEGED_FIELDS_FORBIDDEN',
        message: `Profile edits cannot set role or approval fields: ${forbidden.join(', ')}`,
      });
    }

    const displayName =
      body.displayName !== undefined
        ? String(body.displayName).trim()
        : auth.context.user.displayName;
    const researchFocus =
      body.researchFocus !== undefined
        ? String(body.researchFocus).trim()
        : auth.context.user.researchFocus;

    if (!displayName) {
      return reply.code(400).send({ code: 'INVALID_INPUT', message: 'Display name cannot be empty.' });
    }

    await db.execute(
      `UPDATE users SET display_name = $1, research_focus = $2, updated_at = $3 WHERE id = $4`,
      [displayName, researchFocus, new Date().toISOString(), auth.context.user.id],
    );

    const refreshed = (await getAllUsers(db)).find((u) => u.id === auth.context.user.id)!;
    return reply.send({ user: serializeUserForClient(refreshed, config) });
  });

  // POST /api/workspace/tasks — authenticated active approved users only
  app.post('/api/workspace/tasks', async (request, reply) => {
    const auth = await authenticateBearerToken(db, config, request.headers.authorization);
    if (!auth.ok) {
      return reply.code(auth.statusCode).send({ code: auth.code, message: auth.message });
    }
    const body = (request.body ?? {}) as Record<string, unknown>;
    const title = String(body.title || '').trim();
    if (!title) {
      return reply.code(400).send({ code: 'INVALID_INPUT', message: 'Task title is required.' });
    }
    const id = generateId('tsk');
    const now = new Date().toISOString();
    await db.execute(
      `INSERT INTO tasks (
        id, title, description, list_id, project_id, owner_id, status, priority, category_id,
        start_date, due_date, due_time_label, assignee_ids_json, collaborator_ids_json,
        reviewer_ids_json, watcher_ids_json, dependency_ids_json, restricted, progress,
        review_decision, created_at, updated_at
      ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$20,$21,$22)`,
      [
        id,
        title,
        String(body.description || ''),
        String(body.listId || ''),
        body.projectId ? String(body.projectId) : null,
        auth.context.user.id,
        String(body.status || 'todo'),
        String(body.priority || 'medium'),
        String(body.categoryId || ''),
        String(body.startDate || now),
        String(body.dueDate || now),
        String(body.dueTimeLabel || '17:00'),
        JSON.stringify(Array.isArray(body.assigneeIds) ? body.assigneeIds : [auth.context.user.id]),
        JSON.stringify(Array.isArray(body.collaboratorIds) ? body.collaboratorIds : []),
        JSON.stringify(Array.isArray(body.reviewerIds) ? body.reviewerIds : []),
        JSON.stringify(Array.isArray(body.watcherIds) ? body.watcherIds : []),
        JSON.stringify(Array.isArray(body.dependencyIds) ? body.dependencyIds : []),
        Boolean(body.restricted),
        Number(body.progress ?? 0),
        'pending',
        now,
        now,
      ],
    );
    return reply.code(201).send({ id, title, ownerId: auth.context.user.id });
  });
}
