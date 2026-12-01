module parallel{Type, Type2};

import std::io;
import std::atomic;
import std::collections::list;
import std::os;
import std::math;
import std::thread;

struct ParIter
{
    usz id;
    List{Type}* items;
    List{CachePadding}* workers;
}

struct CachePadding
{
    Atomic{usz} atomic;
}

fn usz CachePadding.increment(&self) @inline => self.atomic.add(1, RELAXED);
fn usz CachePadding.load(&self) @inline => self.atomic.load(ACQUIRE);
fn void CachePadding.store(&self, usz n) @inline => self.atomic.store(n, RELAXED);
fn bool CachePadding.cmp_exchange(&self, usz cur, usz new) @inline {
    return 1 == mem::compare_exchange(&self.atomic.data, cur, new, RELAXED, RELAXED);
} 

alias ParIterFn = fn List{Type2}(ParIter{Type, Type2});

struct ThreadContext
{
    usz id;
    ParIterFn f;
    List{Type}* items;
    List{CachePadding}* workers;
    Mutex* mutex;
    List{Type2}* result;
}

fn int thread_entry(void* arg)
{
    ThreadContext* ctx = (ThreadContext*) arg;
    List{Type2} result = ctx.f({
        .id = ctx.id,
        .items = ctx.items,
        .workers = ctx.workers
    });
    ctx.mutex.lock()!!;
    ctx.result.push_all(result.to_tarray());
    ctx.mutex.unlock()!!;
    allocator::free(mem, ctx);
    return 0;
}

fn List{Type2} spawn_parallel_iter(List{Type} items, ParIterFn f)
{
    List{Type}* heap_items = allocator::new(mem, List{Type});
    heap_items.push_all(items.to_tarray());
    // defer {
    //     heap_items.free();
    //     allocator::free(mem, heap_items);
    // }
    usz nthreads = os::num_cpu();
    usz size = (usz) math::ceil((float) items.len() / nthreads);
    List{CachePadding}* workers = allocator::new(mem, List{CachePadding});
    workers.tinit();
    for (int id; id < nthreads; id++) {
        usz start = math::min((usz)(id*size), items.len());
        usz end = math::min((usz)(start + size), items.len());
        CachePadding cp = { .atomic = { .data = pack(start, end) }};
        workers.push(cp);
    }
    Mutex* mutex = allocator::new(mem, Mutex);
    mutex.init()!!;
    defer {
        mutex.destroy()!!;
        allocator::free(mem, mutex);
    }
    List{Type2}* result = allocator::new(mem, List{Type2});
    result.tinit();
    List{Thread} threads;
    threads.tinit();

    if (f == null) {
        io::printfn("ERROR: Parallel function pointer is null.");
        return {};
    }

    for (int id; id < nthreads; id++) {
        // ThreadContext* ctx = allocator::new(mem, ThreadContext, {
        //     .id = id,
        //     .f = f,
        //     .items = heap_items,
        //     .workers = workers,
        //     .mutex = mutex,
        //     .result = result,
        // });
        ThreadContext* ctx = allocator::new(mem, ThreadContext);
        ctx.id = id;
        ctx.f = f;
        ctx.items = heap_items;
        ctx.workers = workers;
        ctx.mutex = mutex;
        ctx.result = result;
        Thread t;
        threads.push(t);
        // thread::fence(RELEASE);
        thread::fence(SEQ_CONSISTENT);
        t.create(&thread_entry, ctx)!!;
    }

    foreach (t : threads) {
        t.join()!!;
    }

    heap_items.free();
    allocator::free(mem, heap_items);

    List{Type2} final = *@tclone(*result);
    result.free();
    allocator::free(mem, result);

    workers.free();
    allocator::free(mem, workers);

    return final;
}

fn Type? ParIter.next(&self)
{
    CachePadding* worker = &(*self.workers)[self.id];
    usz current, next;

    // LOCAL WORK
    while (true) {
        current = worker.load();
        usz start, end;
        unpack(current, &start, &end);
        if (start >= end) break;
        next = pack(start + 1, end);
        if (worker.cmp_exchange(current, next)) {
            io::printfn("local.start: %s", start);
            return (*self.items)[start];
        }
    }

    // WORK STEALING
    for (int i; i < self.workers.len(); i++) {
        if (i == self.id) continue;
        CachePadding* victim_worker = &(*self.workers)[i];

        while (true) {
            current = victim_worker.load();
            usz start, end;
            unpack(current, &start, &end);
            if (start >= end) break;
            next = pack(start + 1, end);
            if (victim_worker.cmp_exchange(current, next)) {
            io::printfn("steal.start: %s", start);
                return (*self.items)[start];
            }
        }
    }
    return NO_MORE_ELEMENT?;
}

fn usz pack(usz start, usz end)
{
    return (end << 32) | start;
} 

fn void unpack(usz both, usz* a, usz* b)
{ 
    *a = both & 0xffffffff;
    *b = both >> 32; 
}

fn usz usz.saturating_sub(&self, usz other) 
{
    if (other >= *self) return 0;
    return *self - other;
}
