import Foundation
import Playgrounds

indirect enum Expr {
    case add(Expr, Expr)
    case minus(Expr, Expr)
    case times(Expr, Expr)
    case div(Expr, Expr)
    case int(Int)
}

extension Expr {
    func evaluate() -> Int {
        switch self {
        case .add(let expr, let expr2):
            expr.evaluate() + expr2.evaluate()
        case .minus(let expr, let expr2):
            expr.evaluate() - expr2.evaluate()
        case .times(let expr, let expr2):
            expr.evaluate() * expr2.evaluate()
        case .div(let expr, let expr2):
            expr.evaluate() / expr2.evaluate()
        case .int(let int):
            int
        }
    }

    func pretty() -> String {
        switch self {
        case .add(let expr, let expr2):
            "\(expr.pretty()) + \(expr2.pretty())"
        case .minus(let expr, let expr2):
            "\(expr.pretty()) - \(expr2.pretty())"
        case .times(let expr, let expr2):
            "(\(expr.pretty())) * (\(expr2.pretty()))"
        case .div(let expr, let expr2):
            "(\(expr.pretty())) / (\(expr2.pretty()))"
        case .int(let int):
            "\(int)"
        }
    }
}

indirect enum ExprFunctor<R> {
    case add(R, R)
    case minus(R, R)
    case times(R, R)
    case div(R, R)
    case int(Int)
}

extension ExprFunctor {
    func map<O>(_ f: (R) throws -> O) rethrows -> ExprFunctor<O> {
        switch self {
        case .add(let r, let r2):
            try .add(f(r), f(r2))
        case .minus(let r, let r2):
            try .minus(f(r), f(r2))
        case .times(let r, let r2):
            try .times(f(r), f(r2))
        case .div(let r, let r2):
            try .div(f(r), f(r2))
        case .int(let int):
                .int(int)
        }
    }
}

extension ExprFunctor where R == Int {
    func evaluate() -> Int {
        switch self {
        case .add(let expr, let expr2):
            expr + expr2
        case .minus(let expr, let expr2):
            expr - expr2
        case .times(let expr, let expr2):
            expr * expr2
        case .div(let expr, let expr2):
            expr / expr2
        case .int(let int):
            int
        }
    }

}

extension ExprFunctor<String> {
    func pretty() -> String {
        switch self {
        case .add(let expr, let expr2):
            "\(expr) + \(expr2)"
        case .minus(let expr, let expr2):
            "\(expr) - \(expr2)"
        case .times(let expr, let expr2):
            "(\(expr)) * (\(expr2))"
        case .div(let expr, let expr2):
            "(\(expr)) / (\(expr2))"
        case .int(let int):
            "\(int)"
        }
    }
}

struct FixedExpr {
    var expr: ExprFunctor<FixedExpr>
    init(_ expr: ExprFunctor<FixedExpr>) {
        self.expr = expr
    }
}

extension FixedExpr {
    func evaluate() -> Int {
        expr.map { $0.evaluate() }.evaluate()
    }

    func pretty() -> String {
        expr.map { $0.pretty() }.pretty()
    }
}

struct ArrayIndex {
    var idx: Int
    init(_ idx: Int) {
        self.idx = idx
    }
}

extension Array where Element == ExprFunctor<ArrayIndex> {
    func evaluate(at idx: Int) -> Int {
        self[idx].map { self.evaluate(at: $0.idx) }.evaluate()
    }
}

#Playground {
    let sample = Expr.times(Expr.add(.int(5), .int(7)), .int(2))

    let sample2 = FixedExpr(.times(.init(.add(.init(.int(5)), .init(.int(7)))), .init(.int(2))))

    let sample3: [ExprFunctor<ArrayIndex>] = [
        .int(5),
        .int(7),
        .add(.init(0), .init(1)),
        .int(2),
        .times(.init(2), .init(3))
    ]

    let sample4: [ExprFunctor<()>] = [
        .int(5),
        .int(7),
        .add((), ()),
        .int(2),
        .times((), ())
    ]

    print(sample.evaluate())
    print(sample.pretty())
    print(sample2.evaluate())
    print(sample2.pretty())
    print(sample3.evaluate(at: 4))
}
