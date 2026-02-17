# LangGraph Hierarchical RAG Agent - POC

A proof-of-concept implementation of a hierarchical agent system using LangGraph, Weaviate vector database, and Google Gemini LLM.

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Delegating Agent                          │
│                     (LangGraph)                              │
│                                                              │
│  Analyzes Query → Routes to Tools → Compiles Response       │
└──────────────┬────────────────────────────────┬─────────────┘
               │                                │
       ┌───────▼───────┐                ┌──────▼────────┐
       │  RAG Agent    │                │ Chart.js Tool │
       │               │                │               │
       │ • Query DB    │                │ • Generate    │
       │ • Filter      │                │   Chart       │
       │ • Generate    │                │   Config      │
       └───────┬───────┘                └───────────────┘
               │
       ┌───────▼────────┐
       │   Weaviate     │
       │  Vector DB     │
       │ (Multi-tenant) │
       └────────────────┘
```

## ✨ Features

- ✅ **Delegating Agent**: LangGraph-based workflow that routes queries intelligently
- ✅ **RAG Agent**: Retrieval-augmented generation with Weaviate
- ✅ **Chart.js Tool**: Mock chart generation based on data
- ✅ **Multi-tenancy**: Weaviate database with tenant support
- ✅ **Streaming Responses**: Real-time answer streaming
- ✅ **Reference Grouping**: Smart grouping of file references by fileId
- ✅ **Parallel Tool Execution**: Can call multiple tools simultaneously

## 📋 Requirements

- Node.js 18+
- Docker & Docker Compose
- Google Gemini API Key (free tier)

## 🚀 Quick Start

### 1. Start Weaviate Database

```bash
docker-compose up -d
```

Wait for Weaviate to start (~10 seconds), then verify:
```bash
curl http://localhost:8080/v1/.well-known/ready
```

### 2. Install Dependencies

```bash
npm install
```

### 3. Configure Environment

```bash
cp .env.example .env
```

Edit `.env` and add your Google Gemini API key:
```
GOOGLE_API_KEY=your_api_key_here
WEAVIATE_URL=http://localhost:8080
```

Get a free API key: https://makersuite.google.com/app/apikey

### 4. Setup Weaviate Schema & Data

```bash
npm run setup-weaviate
```

This will:
- Create the `DocumentQA` schema with multi-tenancy
- Create a tenant called `default-tenant`
- Insert 6 fictional Q&A entries

### 5. Run Tests

```bash
npm run test-agent
```

This runs automated tests with 5 different query types.

### 6. Interactive Chat

```bash
npm start
```

Try these example queries:
- `What was the Q4 2024 revenue?` (RAG only)
- `Show me the projected growth rates` (Chart only)
- `Tell me about customer retention and visualize it` (Both)

## 📁 Project Structure

```
langgraph-rag-poc/
├── src/
│   ├── agents/
│   │   ├── delegating-agent.ts    # Main LangGraph workflow
│   │   └── rag-agent.ts            # RAG implementation
│   ├── tools/
│   │   └── chartjs-tool.ts         # Chart generation tool
│   ├── setup-weaviate.ts           # Database setup script
│   ├── test-agent.ts               # Automated tests
│   └── index.ts                    # Interactive CLI
├── docker-compose.yml              # Weaviate container
├── package.json
├── tsconfig.json
└── README.md
```

## 🎯 How It Works

### 1. Query Analysis

The Delegating Agent analyzes the user's query to determine:
- Does it need RAG (database retrieval)?
- Does it need chart generation?
- Can it answer directly?

### 2. Tool Routing

Based on analysis, the agent routes to:
- **RAG Agent** → Queries Weaviate, filters relevant docs, generates answer
- **Chart Tool** → Generates mock Chart.js configuration
- **Both** → Executes both tools in parallel
- **Direct** → Answers without tools

### 3. Response Compilation

The agent compiles the final response:
```typescript
{
  answer: string,         // Streaming text answer
  data: Array<           // All reference data
    ChartConfig |        // Chart configurations
    RAGReference         // Document references
  >
}
```

### 4. Reference Formatting

RAG references are grouped by fileId:
```typescript
{
  fileId: "1",
  pages: ["3", "4"],     // Sorted numerically
  question: "...",
  answer: "..."
}
```

## 🧪 Test Scenarios

The POC includes tests for:

1. **RAG Only**: "What was the total revenue for Q4 2024?"
   - Expected: Answer with file references

2. **Chart Only**: "Show me a chart of the projected growth rates"
   - Expected: Chart configuration

3. **Both Tools**: "What are the projected growth rates and can you visualize them?"
   - Expected: Answer + References + Chart

4. **Direct Answer**: "What is machine learning?"
   - Expected: Direct LLM response (no tools)

5. **Multiple References**: "Tell me about customer metrics"
   - Expected: Answer with references from multiple files

## 📊 Sample Data

The database contains 6 fictional entries across 3 files:

**File 1**: Financial data (Q4 revenue, cost drivers)
**File 2**: Customer metrics (retention rate, new customers)
**File 3**: Growth projections (market expansion)

## 🔧 Customization

### Adding More Documents

Edit `src/setup-weaviate.ts` and add entries to `fictionalEntries` array:

```typescript
{
  fileId: '4',
  question: 'Your question',
  answer: 'Your answer',
  pageNumber: ['10', '11'],
}
```

Then re-run:
```bash
npm run setup-weaviate
```

### Changing LLM

To use a local LLM instead of Gemini:

1. Update `src/agents/rag-agent.ts` and `src/agents/delegating-agent.ts`
2. Replace `ChatGoogleGenerativeAI` with your local LLM client
3. Update `.env` with your local LLM endpoint

### Adding More Tools

1. Create tool in `src/tools/your-tool.ts`
2. Add node to graph in `delegating-agent.ts`
3. Update routing logic in `analyzeQuery()`

## 🎬 Video Recording Guidelines

When recording your walkthrough:

1. **Start with architecture overview** (show this README)
2. **Show Docker setup** (`docker-compose up`)
3. **Run setup script** (`npm run setup-weaviate`)
4. **Show database** (browse http://localhost:8080/v1/schema)
5. **Run tests** (`npm run test-agent`)
6. **Interactive demo** (`npm start`) - try all query types
7. **Code walkthrough**:
   - Explain `delegating-agent.ts` (LangGraph workflow)
   - Show `rag-agent.ts` (database querying)
   - Show `chartjs-tool.ts` (tool implementation)
8. **Discuss challenges**:
   - No embedding model → used keyword matching
   - Streaming implementation
   - Reference grouping logic
   - Parallel tool execution

## 📝 Key Implementation Details

### Multi-Tenancy

Weaviate schema includes multi-tenancy:
```typescript
multiTenancyConfig: {
  enabled: true,
}
```

All operations use tenant: `default-tenant`

### No Embedding Model

Since no embedding model is available:
- Used GraphQL `get()` API instead of vector search
- Implemented keyword-based filtering
- In production, would use proper embeddings

### Streaming

Implemented word-by-word streaming:
```typescript
for await (const chunk of agent.streamResponse(query)) {
  console.log(chunk.answer);
  // chunk.data contains all references
}
```

### Reference Grouping

References with same fileId are grouped:
```
File 1 → Pages [3, 4, 7]
File 2 → Pages [12, 14]
```

## 🐛 Troubleshooting

**Weaviate not starting:**
```bash
docker-compose down -v
docker-compose up -d
```

**Connection refused:**
Wait 10 seconds after `docker-compose up` for Weaviate to initialize.

**API key errors:**
Verify `.env` file exists and contains valid `GOOGLE_API_KEY`.

**npm install fails:**
Try:
```bash
rm -rf node_modules package-lock.json
npm install
```

## 📚 Resources

- [LangGraph Docs](https://langchain-ai.github.io/langgraph/)
- [Weaviate Docs](https://weaviate.io/developers/weaviate)
- [Google Gemini API](https://ai.google.dev/tutorials/node_quickstart)

## 🎯 POC Completion Checklist

- ✅ Weaviate setup with Docker
- ✅ Multi-tenancy schema
- ✅ 3+ fictional entries inserted
- ✅ LangGraph hierarchical agents
- ✅ Delegating agent with routing logic
- ✅ Chart.js mock tool
- ✅ RAG agent with Weaviate
- ✅ Streaming responses
- ✅ Data object formatting
- ✅ Reference grouping by fileId
- ✅ Parallel tool execution
- ✅ Interactive CLI
- ✅ Automated tests

## 📄 License

MIT

---

**Built with:** Node.js + TypeScript + LangGraph + Weaviate + Google Gemini
