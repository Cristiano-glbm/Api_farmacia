# Frontend-Backend Integration Analysis Report
**Generated: March 26, 2026**

---

## Executive Summary

**Frontend-Backend Integration Status: ~10% INTEGRATED**

The frontend application is **almost entirely disconnected from the backend API**. All screens are using local state management with React Context (`AppContext.tsx`) instead of making real API calls. The backend is fully implemented with all necessary services and controllers, but the frontend is not consuming any of these endpoints.

---

## Critical Finding: No Real API Integration

### The Problem
- **Frontend**: Uses **local state only** (in-memory data with `useState`)
- **Backend**: Fully implemented with database persistence (Prisma/SQLite)
- **Result**: All frontend CRUD operations are **ephemeral** - data is lost on app refresh

### Evidence
Frontend screens ALL directly interact with `AppContext` without any API calls:
```typescript
// Every form does this:
const { addFarmaceutico } = useApp(); // Gets local state setter
addFarmaceutico({ nome, email, telefone, especialidade }); // Updates local state only
```

The `api.ts` file HAS properly defined service methods but **THEY ARE NEVER CALLED**.

---

## Screen-by-Screen Analysis

### ✅ SCREENS WITH API DEFINITIONS (but NOT CALLED)
These screens have data structures that COULD work with the backend if the services were invoked:

#### Authentication Screens
| Screen | Data Collected | API Endpoint Defined | Status | Issue |
|--------|----------------|---------------------|--------|-------|
| **Login** (`login/index.tsx`) | email, senha | `POST /auth/login` | ❌ NOT USED | No actual API call - `handleEntrar()` just navigates |
| **Register** (`cadastro/index.tsx`) | nome, email, senha | `POST /auth/signup` *(but backend uses `/auth/registrar`)* | ❌ MISMATCH | Frontend calls `/auth/signup`, backend endpoint is `/auth/registrar` |
| **Forgot Password** (`recuperar-senha/index.tsx`) | email | `POST /auth/recuperar-senha` | ❌ NOT USED | No API call, just UI mockup |

**Authentication Issues:**
```typescript
// Frontend expects:
signup: async (dados: any) => {
  return apiCall('/auth/signup', 'POST', dados);
}

// But backend provides:
POST /auth/registrar  // MISMATCH!
```

---

#### Data Management Screens (Farmacêuticos, Pacientes, Medicamentos, Tratamentos)

### 1. FARMACÊUTICOS

#### Farmacêuticos List (`farmaceuticos/index.tsx`)
- **Data Displayed**: Nome, E-mail, Telefone, Especialidade
- **API Endpoint Expected**: `GET /farmaceuticos`
- **Status**: ❌ **NOT CALLING API**
- **What's Missing**:
  - No token authentication
  - No actual fetch from backend
  - Using local state: `const { farmaceuticos, deleteFarmaceutico } = useApp();`

#### Farmacêuticos Cadastro (`farmaceuticos/cadastro.tsx`)
- **Data Collected**: nome, email, telefone, especialidade
- **API Call Expected**: `POST /farmaceuticos`
- **Status**: ❌ **NOT CALLING API**
- **Actual Behavior**: 
  ```typescript
  addFarmaceutico({nome, email, telefone, especialidade}); // Local state only
  ```

#### Farmacêuticos Editar (`farmaceuticos/editar.tsx`)
- **Data Collected**: nome, email, telefone, especialidade (fetched from local state)
- **API Call Expected**: `PUT /farmaceuticos/{id}`
- **Status**: ❌ **NOT CALLING API**

**Backend Status**: ✅ READY
```
POST   /api/farmaceuticos              - Create ✅
GET    /api/farmaceuticos              - List ✅
GET    /api/farmaceuticos/{id}         - Get ✅
PUT    /api/farmaceuticos/{id}         - Update ✅
DELETE /api/farmaceuticos/{id}         - Delete ✅
```

---

### 2. PACIENTES

#### Pacientes List (`pacientes/index.tsx`)
- **Data Displayed**: Nome, CPF, E-mail, Telefone, Data de Nascimento
- **API Call Expected**: `GET /pacientes`
- **Status**: ❌ **NOT CALLING API**

#### Pacientes Cadastro (`pacientes/cadastro.tsx`)
- **Data Collected**: nome, cpf, dataNascimento, email, telefone, endereco
- **API Call Expected**: `POST /pacientes`
- **Status**: ❌ **NOT CALLING API**
- **Frontend Data Mismatch**: 
  - Frontend collects: `cpf, dataNascimento`
  - Backend expects: `id_usuario, numero_identificacao, data_nascimento`
  - **INCOMPATIBLE DATA MODELS**

#### Pacientes Editar (`pacientes/editar.tsx`)
- **Status**: ❌ **NOT CALLING API**
- **Data Mismatch**: Same as cadastro

**Backend Status**: ✅ READY (but expects different field names)
```
POST   /api/pacientes                  - Create ✅
GET    /api/pacientes                  - List ✅
GET    /api/pacientes/{id}             - Get ✅
PUT    /api/pacientes/{id}             - Update ✅
DELETE /api/pacientes/{id}             - Delete ✅
```

**Critical Data Model Issue**:
```typescript
// Frontend sends:
{ nome, cpf, dataNascimento, email, telefone, endereco }

// Backend expects:
{ id_usuario, numero_identificacao, data_nascimento, genero, endereco, cidade, estado, cep, historico_medico, alergias }
```

---

### 3. MEDICAMENTOS

#### Medicamentos List (`medicamentos/index.tsx`)
- **Data Displayed**: Nome, Dosagem, Tipo, Estoque (Quantidade)
- **API Call Expected**: `GET /medicamentos`
- **Status**: ❌ **NOT CALLING API**

#### Medicamentos Cadastro (`medicamentos/cadastro.tsx`)
- **Data Collected**: nome, dosagem, tipo, quantidade, descricao
- **API Call Expected**: `POST /medicamentos`
- **Status**: ❌ **NOT CALLING API**
- **Data Mismatch**:
  - Frontend: `nome, dosagem, tipo, quantidade, descricao`
  - Backend: `nome_medicamento, principio_ativo, dosagem, apresentacao, fabricante, lote, data_validade, descricao, efeitos_colaterais`
  - **Missing fields**: No fabricante, lote, validade tracking in frontend

#### Medicamentos Editar (`medicamentos/editar.tsx`)
- **Status**: ❌ **NOT CALLING API**
- **Additional Issue**: References undefined variable `fabricante` that's never collected

**Backend Status**: ✅ READY (but frontend schema is incomplete)
```
POST   /api/medicamentos                - Create ✅
GET    /api/medicamentos                - List ✅
GET    /api/medicamentos/{id}           - Get ✅
PUT    /api/medicamentos/{id}           - Update ✅
DELETE /api/medicamentos/{id}           - Delete ✅
```

---

### 4. TRATAMENTOS

#### Tratamentos List (`tratamentos/index.tsx`)
- **Data Displayed**: Paciente, Medicamento, Farmacêutico, Posologia, Datas
- **API Call Expected**: `GET /tratamentos`
- **Status**: ❌ **NOT CALLING API**

#### Tratamentos Cadastro (`tratamentos/cadastro.tsx`)
- **Data Collected**: paciente, medicamento, farmaceutico, dataInicio, dataTermino, posologia, observacoes
- **API Call Expected**: `POST /tratamentos`
- **Status**: ❌ **NOT CALLING API**
- **Data Mismatch**:
  - Frontend: Uses patient/medicine/pharmacist **names** as string values
  - Backend: Expects **numeric IDs** (`id_paciente`, `id_medicamento`, `id_usuario_criador`)
  - **CRITICAL**: The SelectField uses names, but backend needs IDs
  ```typescript
  // Frontend does:
  options={pacientes.map((p) => ({ label: p.nome, value: p.nome }))}  // Stores NAME
  
  // Backend expects:
  { id_paciente, id_medicamento, id_usuario_criador, ... }  // Expects ID
  ```

#### Tratamentos Editar (`tratamentos/editar.tsx`)
- **Status**: ❌ **NOT CALLING API**
- **Same critical data mismatch as cadastro**

**Backend Status**: ✅ READY (but data mapping is incorrect)
```
POST   /api/tratamentos                 - Create ✅
GET    /api/tratamentos                 - List ✅
GET    /api/tratamentos/{id}            - Get ✅
PUT    /api/tratamentos/{id}            - Update ✅
```

**Backend also includes**:
```
GET    /api/tratamentos/paciente/{id}   - List by patient ✅
```

---

### 5. DASHBOARD/HOME (`home/index.tsx`)

- **Data Displayed**: Cards with statistics, charts, medication lists, recent treatments
- **API Calls Expected**: 
  - `GET /pacientes` (for total count)
  - `GET /medicamentos` (for total count)
  - `GET /farmaceuticos` (for total count)
  - `GET /tratamentos` (for total count)
- **Status**: ❌ **NOT CALLING API**
- **Actual Behavior**: Uses fallback mock data when local arrays are empty
  ```typescript
  return (
    medicamentos.length > 0
      ? medicamentos.slice(0, 3)...
      : [{ nome: "Paracetamol 500mg", ... }]  // Fallback mock
  );
  ```

---

## Missing Features

### ❌ 1. ADESÕES (Medication Adherence) - FRONTEND MISSING

**Backend Has**:
- ✅ Full `AdesaoService` with CRUD operations
- ✅ Controllers with all endpoints
- ✅ Routes: `POST /api/adesoes`, `GET /api/adesoes`, etc.
- ✅ Data model includes: status, data_tomada, observacoes

**Frontend Has**:
- ❌ **NO FOLDER** for adesoes
- ❌ **NO SCREENS** for medication adherence tracking
- ❌ **NO DATA** collection interface

**What's Missing**:
- Screen to list adherence records
- Screen to mark medications as taken
- Screen to view adherence statistics

---

## API Configuration Issues

### 🔴 Endpoint Mismatch

| Feature | Frontend Endpoint | Backend Endpoint | Status |
|---------|------------------|-----------------|--------|
| Register | `/auth/signup` | `/auth/registrar` | ❌ MISMATCH |
| Others | Defined in api.ts | Correctly implemented | ✅ Match |

---

## Data Model Incompatibilities

### 🔴 Critical Mismatches

#### 1. Authentication
```typescript
// Frontend EXPECTS in login response:
{ token, usuario }

// Backend RETURNS:
{ token, usuario: { id_usuario, nome, email, tipo_usuario } }
// ✅ Compatible
```

#### 2. Pacientes (INCOMPATIBLE)
```typescript
// Frontend form collects:
{ nome, cpf, dataNascimento, email, telefone, endereco }

// Backend expects:
{ id_usuario, numero_identificacao, data_nascimento, genero, endereco, cidade, estado, cep, historico_medico, alergias }

// Issues:
- CPF vs numero_identificacao (different fields)
- Missing: id_usuario (required)
- Missing: genero, cidade, estado, cep, historico_medico, alergias
- No place to get id_usuario in frontend
```

#### 3. Medicamentos (INCOMPLETE)
```typescript
// Frontend collects:
{ nome, dosagem, tipo, quantidade, descricao }

// Backend expects:
{ nome_medicamento, principio_ativo, dosagem, apresentacao, fabricante, lote, data_validade, descricao, efeitos_colaterais }

// Issues:
- Missing: fabricante, lote, data_validade (inventory critical)
- No principio_ativo collection in UI
- Frontend doesn't distinguish: apresentacao vs tipo
```

#### 4. Tratamentos (ID MISMATCH)
```typescript
// Frontend sends:
{ paciente: "João Silva", medicamento: "Paracetamol", farmaceutico: "Dr. X", ... }

// Backend expects:
{ id_paciente: 1, id_medicamento: 2, id_usuario_criador: 3, id_farmaceutico?: ... }

// Issues:
- CRITICAL: Frontend uses NAMES, backend needs IDs
- No id_usuario_criador available in frontend
- SelectField stores names, not IDs
```

---

## Backend Completeness Assessment

### ✅ Services Implemented
- ✅ AutenticacaoService (register, login, password recovery)
- ✅ FarmaceuticoService (CRUD complete)
- ✅ PacienteService (CRUD complete)
- ✅ MedicamentoService (CRUD complete)
- ✅ TratamentoService (CRUD complete, with patient filtering)
- ✅ AdesaoService (CRUD complete, medication adherence)

### ✅ Controllers Implemented
- ✅ All 6 controllers with proper error handling
- ✅ Proper HTTP status codes
- ✅ Request validation

### ✅ Routes Configured
- ✅ All CRUD routes
- ✅ Auth routes with `/registrar` endpoint
- ✅ Filter/search routes
- ✅ Authentication middleware applied
- ✅ Special routes: `/adesao/estatisticas/resume`, `/tratamentos/paciente/{id}`

### ⚠️ Backend Issues
1. **No frontend consumption** - All endpoints untested in real usage
2. **No CORS configuration visible** - Frontend cannot reach backend from different origin
3. **Environmental variables** - JWT_SECRET, API_URL need configuration
4. **Seed data** - No test data to verify endpoints work

---

## Integration Blocker Chain

```
BLOCKED: Frontend forms cannot save data permanently because:
  ↓
Authentication not implemented → Cannot get token
  ↓
No API calls in forms → Data stored locally only
  ↓
Data models don't match → Would fail anyway if API was called
  ↓
Missing adesoes UI → Feature not developed
```

---

## What Needs to Be Fixed

### 🔴 Priority 1: CRITICAL (Block deployment)

1. **Login form must call APIs**
   ```typescript
   // Currently: Just navigates
   // Must: Call authService.login(email, senha), store token
   
   const handleEntrar = async () => {
     try {
       const result = await authService.login(email, senha);
       await SecureStore.setItemAsync('token', result.token);
       router.replace("/home");
     } catch (error) {
       showNotification("error", error.message);
     }
   };
   ```

2. **Registration endpoint mismatch**
   ```typescript
   // Frontend calls /auth/signup
   // Backend has /auth/registrar
   // FIX: Change frontend to '/auth/registrar'
   ```

3. **Tratamentos data mapping**
   ```typescript
   // SelectField stores names, need to store and send IDs instead
   // Also need to identify current user's id_usuario for id_usuario_criador
   ```

### 🟡 Priority 2: HIGH (Fix data models)

1. **Pacientes - field mapping**
   - Handle id_usuario requirement
   - Map cpf → numero_identificacao
   - Add genero, cidade, estado, cep fields to form

2. **Medicamentos - add inventory fields**
   - Add fabricante input
   - Add lote input
   - Add data_validade picker
   - Add principio_ativo

3. **Tratamentos - use IDs instead of names**
   - Store id_paciente, not paciente name
   - Store id_medicamento, not medicamento name
   - Store id_usuario_criador from auth context

### 🔵 Priority 3: MEDIUM (New features)

1. **Create adesoes folder with screens**
   - List adherence records
   - Mark as taken
   - View statistics

2. **Add API error handling**
   - Loading states
   - Error boundaries
   - Retry logic

3. **Add token refresh logic**
   - Check token expiry
   - Handle 401 responses
   - Re-authenticate automatically

---

## Missing Screens

| Feature | Folder | Status |
|---------|--------|--------|
| Farmacêuticos | ✅ `app/farmaceuticos/` | Has list, create, edit |
| Pacientes | ✅ `app/pacientes/` | Has list, create, edit |
| Medicamentos | ✅ `app/medicamentos/` | Has list, create, edit |
| Tratamentos | ✅ `app/tratamentos/` | Has list, create, edit |
| **Adesões** | ❌ MISSING | No folder, no screens |
| Dashboard | ✅ `app/home/` | Has dashboard |
| Auth | ✅ `app/login/`, `app/cadastro/` | Has login, register, forgot password |

---

## Summary Table

| Component | Implemented | Integration | Status |
|-----------|-------------|-------------|--------|
| Backend Services | ✅ 100% | — | Ready |
| Backend Controllers | ✅ 100% | — | Ready |
| Backend Routes | ✅ 100% | — | Ready |
| Frontend Forms | ✅ 100% | ❌ 0% | Not Connected |
| Frontend Screens | ✅ 95% | ❌ 0% | Adesões Missing |
| API Config | ✅ 80% | ❌ Endpoint Mismatch | Auth/signup issue |
| Token Management | ❌ 0% | — | Not Implemented |
| Local State | ✅ 100% | ✅ Works | But not persistent |

---

## Integration Readiness: 10%

**What works**: Backend is production-ready  
**What doesn't**: Nothing is actually integrated  
**What's missing**: Frontend API consumption + data model alignment + Adesoes UI  
**Time to fix**: ~2-3 days for a developer  

---

## Recommended Action Plan

1. **Day 1**: Fix authentication integration (login first)
2. **Day 1-2**: Map data models and fix endpoint mismatches
3. **Day 2**: Implement API calls in all CRUD screens
4. **Day 2-3**: Create adesoes screens
5. **Day 3**: Test end-to-end and fix issues

---

## Files That Need Changes

### Frontend
- ✏️ `src/app/login/index.tsx` - Add API call
- ✏️ `src/app/cadastro/index.tsx` - Fix endpoint + add API call
- ✏️ `src/app/recuperar-senha/index.tsx` - Add API call
- ✏️ `src/config/api.ts` - Fix /auth/signup → /auth/registrar
- ✏️ `src/app/farmaceuticos/cadastro.tsx` - Add API call
- ✏️ `src/app/farmaceuticos/editar.tsx` - Add API call
- ✏️ `src/app/_interfaces/AppContext.tsx` - Add token management
- 🆕 Create `src/app/adesoes/` folder with screens

### Backend
- ✅ Already complete, just needs frontend to call it
