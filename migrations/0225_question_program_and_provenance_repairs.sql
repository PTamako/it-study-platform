-- Repair six incomplete FE B programs and supply Chinese reasoning for the 40 existing growth algorithms.
-- Stable IDs, choices, keys, attempts, scores and review history are preserved.
-- Backfill missing SG provenance honestly; the historical authoring method was not recorded.
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】1から11までの整数を順に処理する。最後の total の値はどれか。

total ← 0
for i を 1 から 11 まで増やす
  if i mod 3 = 0 ならば total ← total + i
endfor
return total', explanation='3の倍数だけを足す。対象は 3、6、9 なので合計 18。
中文解析：依次检查区间内的整数，只累加除以给定除数后余数为0的数；没有命中条件的数不参与求和。' WHERE id='fe-growth1-b-algo-001' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】1から11までの整数を順に処理する。最後の total の値はどれか。

total ← 0
for i を 1 から 11 まで増やす
  if i mod 3 = 0 ならば total ← total + i
endfor
return total' AND explanation='3の倍数だけを足す。対象は 3、6、9 なので合計 18。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】1から15までの整数を順に処理する。最後の total の値はどれか。

total ← 0
for i を 1 から 15 まで増やす
  if i mod 4 = 0 ならば total ← total + i
endfor
return total', explanation='4の倍数だけを足す。対象は 4、8、12 なので合計 24。
中文解析：依次检查区间内的整数，只累加除以给定除数后余数为0的数；没有命中条件的数不参与求和。' WHERE id='fe-growth1-b-algo-002' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】1から15までの整数を順に処理する。最後の total の値はどれか。

total ← 0
for i を 1 から 15 まで増やす
  if i mod 4 = 0 ならば total ← total + i
endfor
return total' AND explanation='4の倍数だけを足す。対象は 4、8、12 なので合計 24。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】配列番号は1から始まる。累積和 p[0]=0, p[i]=p[i-1]+a[i] を作った。2番目から5番目までの合計を p[right]-p[left-1] で求めるといくつか。

a ← {4, 1, 7, 2, 6, 3}
p[0] ← 0
for i を 1 から 6 まで増やす
  p[i] ← p[i-1] + a[i]
endfor
return p[5] - p[1]', explanation='累積和は {0, 4, 5, 12, 14, 20, 23}。p[5]=20，p[1]=4 なので差は 16。
中文解析：前缀和p[i]包含从第1项到第i项的总和。求闭区间[left,right]的和时，用p[right]减去p[left−1]，注意不能减p[left]。' WHERE id='fe-growth1-b-algo-003' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】配列番号は1から始まる。累積和 p[0]=0, p[i]=p[i-1]+a[i] を作った。2番目から5番目までの合計を p[right]-p[left-1] で求めるといくつか。

a ← {4, 1, 7, 2, 6, 3}
p[0] ← 0
for i を 1 から 6 まで増やす
  p[i] ← p[i-1] + a[i]
endfor
return p[5] - p[1]' AND explanation='累積和は {0, 4, 5, 12, 14, 20, 23}。p[5]=20，p[1]=4 なので差は 16。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】配列番号は1から始まる。累積和 p[0]=0, p[i]=p[i-1]+a[i] を作った。3番目から6番目までの合計を p[right]-p[left-1] で求めるといくつか。

a ← {6, 3, 1, 8, 5, 2}
p[0] ← 0
for i を 1 から 6 まで増やす
  p[i] ← p[i-1] + a[i]
endfor
return p[6] - p[2]', explanation='累積和は {0, 6, 9, 10, 18, 23, 25}。p[6]=25，p[2]=9 なので差は 16。
中文解析：前缀和p[i]包含从第1项到第i项的总和。求闭区间[left,right]的和时，用p[right]减去p[left−1]，注意不能减p[left]。' WHERE id='fe-growth1-b-algo-004' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】配列番号は1から始まる。累積和 p[0]=0, p[i]=p[i-1]+a[i] を作った。3番目から6番目までの合計を p[right]-p[left-1] で求めるといくつか。

a ← {6, 3, 1, 8, 5, 2}
p[0] ← 0
for i を 1 から 6 まで増やす
  p[i] ← p[i-1] + a[i]
endfor
return p[6] - p[2]' AND explanation='累積和は {0, 6, 9, 10, 18, 23, 25}。p[6]=25，p[2]=9 なので差は 16。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】配列は昇順で番号は1から始まる。各反復で中央要素を1回比較する。値 14 が見つかるまでの比較回数はどれか。

a ← {2, 5, 7, 11, 14, 18, 21}
left ← 1, right ← 7
while left ≤ right
  mid ← floor((left + right) / 2)
  if a[mid] = 14 ならば終了
  if a[mid] < 14 ならば left ← mid + 1
  else right ← mid - 1
endwhile', explanation='中央要素の比較順は a[4]=11 → a[6]=18 → a[5]=14。一致まで 3 回比較する。
中文解析：每轮先取左右端点平均值向下取整作为中点，只把对该中间元素的一次比较计入次数；命中目标后立即结束。' WHERE id='fe-growth1-b-algo-005' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】配列は昇順で番号は1から始まる。各反復で中央要素を1回比較する。値 14 が見つかるまでの比較回数はどれか。

a ← {2, 5, 7, 11, 14, 18, 21}
left ← 1, right ← 7
while left ≤ right
  mid ← floor((left + right) / 2)
  if a[mid] = 14 ならば終了
  if a[mid] < 14 ならば left ← mid + 1
  else right ← mid - 1
endwhile' AND explanation='中央要素の比較順は a[4]=11 → a[6]=18 → a[5]=14。一致まで 3 回比較する。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】配列は昇順で番号は1から始まる。各反復で中央要素を1回比較する。値 6 が見つかるまでの比較回数はどれか。

a ← {3, 6, 9, 12, 15, 18, 21, 24, 27}
left ← 1, right ← 9
while left ≤ right
  mid ← floor((left + right) / 2)
  if a[mid] = 6 ならば終了
  if a[mid] < 6 ならば left ← mid + 1
  else right ← mid - 1
endwhile', explanation='中央要素の比較順は a[5]=15 → a[2]=6。一致まで 2 回比較する。
中文解析：每轮先取左右端点平均值向下取整作为中点，只把对该中间元素的一次比较计入次数；命中目标后立即结束。' WHERE id='fe-growth1-b-algo-006' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】配列は昇順で番号は1から始まる。各反復で中央要素を1回比較する。値 6 が見つかるまでの比較回数はどれか。

a ← {3, 6, 9, 12, 15, 18, 21, 24, 27}
left ← 1, right ← 9
while left ≤ right
  mid ← floor((left + right) / 2)
  if a[mid] = 6 ならば終了
  if a[mid] < 6 ならば left ← mid + 1
  else right ← mid - 1
endwhile' AND explanation='中央要素の比較順は a[5]=15 → a[2]=6。一致まで 2 回比較する。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】隣り合う要素が逆順なら交換する昇順バブルソートを行う。交換の総回数はどれか。

a ← {5, 1, 4, 2, 3}
n ← 5
count ← 0
for i を 1 から 4 まで増やす
  for j を 1 から n - i まで増やす
    if a[j] > a[j+1] なら a[j] と a[j+1] を交換し count を1増やす
  endfor
endfor
return count', explanation='隣接交換1回で逆転対が1組解消する。元の配列の逆転対は 6 組なので交換は 6 回。
中文解析：先把交换次数count初始化为0并明确数组长度n。每次相邻逆序元素交换会消去一个逆序对，因此总交换次数等于初始逆序对数。' WHERE id='fe-growth1-b-algo-007' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】隣り合う要素が逆順なら交換する昇順バブルソートを行う。交換の総回数はどれか。

a ← {5, 1, 4, 2, 3}
for i を 1 から 4 まで増やす
  for j を 1 から n - i まで増やす
    if a[j] > a[j+1] なら a[j] と a[j+1] を交換し count を1増やす
  endfor
endfor
return count' AND explanation='隣接交換1回で逆転対が1組解消する。元の配列の逆転対は 6 組なので交換は 6 回。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】隣り合う要素が逆順なら交換する昇順バブルソートを行う。交換の総回数はどれか。

a ← {4, 3, 1, 5, 2, 6}
n ← 6
count ← 0
for i を 1 から 5 まで増やす
  for j を 1 から n - i まで増やす
    if a[j] > a[j+1] なら a[j] と a[j+1] を交換し count を1増やす
  endfor
endfor
return count', explanation='隣接交換1回で逆転対が1組解消する。元の配列の逆転対は 6 組なので交換は 6 回。
中文解析：先把交换次数count初始化为0并明确数组长度n。每次相邻逆序元素交换会消去一个逆序对，因此总交换次数等于初始逆序对数。' WHERE id='fe-growth1-b-algo-008' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】隣り合う要素が逆順なら交換する昇順バブルソートを行う。交換の総回数はどれか。

a ← {4, 3, 1, 5, 2, 6}
for i を 1 から 5 まで増やす
  for j を 1 から n - i まで増やす
    if a[j] > a[j+1] なら a[j] と a[j+1] を交換し count を1増やす
  endfor
endfor
return count' AND explanation='隣接交換1回で逆転対が1組解消する。元の配列の逆転対は 6 組なので交換は 6 回。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】配列の要素を右に2位置循環移動し，先頭要素を表示する。表示値はどれか。

a ← {10, 20, 30, 40, 50}
repeat 2 回
  last ← a[5]
  for i を 5 から 2 まで減らす
    a[i] ← a[i-1]
  endfor
  a[1] ← last
endrepeat
return a[1]', explanation='右循環移動した結果は {40, 50, 10, 20, 30}。先頭要素は 40。
中文解析：每轮先保存末尾元素，再从右向左移动其余元素，最后把保存值放到首位。移动次数可以对数组长度取余。' WHERE id='fe-growth1-b-algo-009' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】配列の要素を右に2位置循環移動し，先頭要素を表示する。表示値はどれか。

a ← {10, 20, 30, 40, 50}
repeat 2 回
  last ← a[5]
  for i を 5 から 2 まで減らす
    a[i] ← a[i-1]
  endfor
  a[1] ← last
endrepeat
return a[1]' AND explanation='右循環移動した結果は {40, 50, 10, 20, 30}。先頭要素は 40。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】配列の要素を右に4位置循環移動し，先頭要素を表示する。表示値はどれか。

a ← {3, 6, 9, 12, 15, 18}
repeat 4 回
  last ← a[6]
  for i を 6 から 2 まで減らす
    a[i] ← a[i-1]
  endfor
  a[1] ← last
endrepeat
return a[1]', explanation='右循環移動した結果は {9, 12, 15, 18, 3, 6}。先頭要素は 9。
中文解析：每轮先保存末尾元素，再从右向左移动其余元素，最后把保存值放到首位。移动次数可以对数组长度取余。' WHERE id='fe-growth1-b-algo-010' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】配列の要素を右に4位置循環移動し，先頭要素を表示する。表示値はどれか。

a ← {3, 6, 9, 12, 15, 18}
repeat 4 回
  last ← a[6]
  for i を 6 から 2 まで減らす
    a[i] ← a[i-1]
  endfor
  a[1] ← last
endrepeat
return a[1]' AND explanation='右循環移動した結果は {9, 12, 15, 18, 3, 6}。先頭要素は 9。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】空のスタックに次の操作を順に適用した直後の最上位の値はどれか。push(x) は x を積み，pop() は最上位を取り除く。

push(4) → push(8) → push(3) → pop() → push(6) → pop()
return top()', explanation='スタック（底→先頭）の推移は {4} → {4, 8} → {4, 8, 3} → {4, 8} → {4, 8, 6} → {4, 8}。最終的な最上位は 8。
中文解析：栈遵循后进先出。push在栈顶加入元素，pop删除栈顶；top仅查看最后剩下的栈顶，不再删除。' WHERE id='fe-growth1-b-algo-011' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】空のスタックに次の操作を順に適用した直後の最上位の値はどれか。push(x) は x を積み，pop() は最上位を取り除く。

push(4) → push(8) → push(3) → pop() → push(6) → pop()
return top()' AND explanation='スタック（底→先頭）の推移は {4} → {4, 8} → {4, 8, 3} → {4, 8} → {4, 8, 6} → {4, 8}。最終的な最上位は 8。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】空のスタックに次の操作を順に適用した直後の最上位の値はどれか。push(x) は x を積み，pop() は最上位を取り除く。

push(2) → push(7) → pop() → push(5) → push(9) → pop()
return top()', explanation='スタック（底→先頭）の推移は {2} → {2, 7} → {2} → {2, 5} → {2, 5, 9} → {2, 5}。最終的な最上位は 5。
中文解析：栈遵循后进先出。push在栈顶加入元素，pop删除栈顶；top仅查看最后剩下的栈顶，不再删除。' WHERE id='fe-growth1-b-algo-012' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】空のスタックに次の操作を順に適用した直後の最上位の値はどれか。push(x) は x を積み，pop() は最上位を取り除く。

push(2) → push(7) → pop() → push(5) → push(9) → pop()
return top()' AND explanation='スタック（底→先頭）の推移は {2} → {2, 7} → {2} → {2, 5} → {2, 5, 9} → {2, 5}。最終的な最上位は 5。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】空の先入先出キューに次の操作を適用する。enq(x) は末尾に追加，deq() は先頭を削除する。最後の先頭要素はどれか。

enq(4) → enq(9) → deq() → enq(7) → enq(3) → deq()
return front()', explanation='キュー（先頭→末尾）の推移は {4} → {4, 9} → {9} → {9, 7} → {9, 7, 3} → {7, 3}。最後の先頭は 7。
中文解析：队列遵循先进先出。enq加入队尾，deq删除队首；front返回所有操作完成后仍留在队首的元素。' WHERE id='fe-growth1-b-algo-013' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】空の先入先出キューに次の操作を適用する。enq(x) は末尾に追加，deq() は先頭を削除する。最後の先頭要素はどれか。

enq(4) → enq(9) → deq() → enq(7) → enq(3) → deq()
return front()' AND explanation='キュー（先頭→末尾）の推移は {4} → {4, 9} → {9} → {9, 7} → {9, 7, 3} → {7, 3}。最後の先頭は 7。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】空の先入先出キューに次の操作を適用する。enq(x) は末尾に追加，deq() は先頭を削除する。最後の先頭要素はどれか。

enq(5) → enq(6) → enq(2) → deq() → enq(8) → deq()
return front()', explanation='キュー（先頭→末尾）の推移は {5} → {5, 6} → {5, 6, 2} → {6, 2} → {6, 2, 8} → {2, 8}。最後の先頭は 2。
中文解析：队列遵循先进先出。enq加入队尾，deq删除队首；front返回所有操作完成后仍留在队首的元素。' WHERE id='fe-growth1-b-algo-014' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】空の先入先出キューに次の操作を適用する。enq(x) は末尾に追加，deq() は先頭を削除する。最後の先頭要素はどれか。

enq(5) → enq(6) → enq(2) → deq() → enq(8) → deq()
return front()' AND explanation='キュー（先頭→末尾）の推移は {5} → {5, 6} → {5, 6, 2} → {6, 2} → {6, 2, 8} → {2, 8}。最後の先頭は 2。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】連続する同じ英字を「文字+連続回数」に置き換える。次のプログラムに文字列 AAABBCCCCD を与えた結果はどれか。

result ← 空文字列
同じ文字が連続する各区間について
  result ← result + その文字 + 区間の長さ
endfor
return result', explanation='連続区間は Aが3個、Bが2個、Cが4個、Dが1個。符号化すると A3B2C4D1。
中文解析：把连续相同字符作为一组，输出该字符及这一组的长度。不同位置、没有相邻的同一字符不能合并为同一组。' WHERE id='fe-growth1-b-algo-015' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】連続する同じ英字を「文字+連続回数」に置き換える。次のプログラムに文字列 AAABBCCCCD を与えた結果はどれか。

result ← 空文字列
同じ文字が連続する各区間について
  result ← result + その文字 + 区間の長さ
endfor
return result' AND explanation='連続区間は Aが3個、Bが2個、Cが4個、Dが1個。符号化すると A3B2C4D1。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】連続する同じ英字を「文字+連続回数」に置き換える。次のプログラムに文字列 KKLLLMMMMNN を与えた結果はどれか。

result ← 空文字列
同じ文字が連続する各区間について
  result ← result + その文字 + 区間の長さ
endfor
return result', explanation='連続区間は Kが2個、Lが3個、Mが4個、Nが2個。符号化すると K2L3M4N2。
中文解析：把连续相同字符作为一组，输出该字符及这一组的长度。不同位置、没有相邻的同一字符不能合并为同一组。' WHERE id='fe-growth1-b-algo-016' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】連続する同じ英字を「文字+連続回数」に置き換える。次のプログラムに文字列 KKLLLMMMMNN を与えた結果はどれか。

result ← 空文字列
同じ文字が連続する各区間について
  result ← result + その文字 + 区間の長さ
endfor
return result' AND explanation='連続区間は Kが2個、Lが3個、Mが4個、Nが2個。符号化すると K2L3M4N2。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】次の処理で XOR はビットごとの排他的論理和を表す。表示される整数はいくつか。

values ← {5, 3, 6, 1}
x ← 0
for 各 value in values
  x ← x XOR value
endfor
return x', explanation='順に XOR を計算する。5 XOR 3 XOR 6 XOR 1 = 1。同じビット位置の1の数が奇数なら結果のビットは1。
中文解析：逐位执行异或；同一位上1的数量为奇数时结果为1，为偶数时结果为0。这里不是普通加法或按位或。' WHERE id='fe-growth1-b-algo-017' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】次の処理で XOR はビットごとの排他的論理和を表す。表示される整数はいくつか。

values ← {5, 3, 6, 1}
x ← 0
for 各 value in values
  x ← x XOR value
endfor
return x' AND explanation='順に XOR を計算する。5 XOR 3 XOR 6 XOR 1 = 1。同じビット位置の1の数が奇数なら結果のビットは1。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】次の処理で XOR はビットごとの排他的論理和を表す。表示される整数はいくつか。

values ← {12, 7, 9, 2}
x ← 0
for 各 value in values
  x ← x XOR value
endfor
return x', explanation='順に XOR を計算する。12 XOR 7 XOR 9 XOR 2 = 0。同じビット位置の1の数が奇数なら結果のビットは1。
中文解析：逐位执行异或；同一位上1的数量为奇数时结果为1，为偶数时结果为0。这里不是普通加法或按位或。' WHERE id='fe-growth1-b-algo-018' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】次の処理で XOR はビットごとの排他的論理和を表す。表示される整数はいくつか。

values ← {12, 7, 9, 2}
x ← 0
for 各 value in values
  x ← x XOR value
endfor
return x' AND explanation='順に XOR を計算する。12 XOR 7 XOR 9 XOR 2 = 0。同じビット位置の1の数が奇数なら結果のビットは1。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】正整数 45 を2進表現したとき，1のビット数を次の手順で数える。count はいくつになるか。

x ← 45
count ← 0
while x > 0
  count ← count + (x mod 2)
  x ← floor(x / 2)
endwhile
return count', explanation='45 の2進表現は 101101。1の数は 4 個なので count=4。
中文解析：每轮用mod 2取得最低位并累加，然后把x除以2向下取整。直到x为0时，count等于原数二进制中1的个数。' WHERE id='fe-growth1-b-algo-019' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】正整数 45 を2進表現したとき，1のビット数を次の手順で数える。count はいくつになるか。

x ← 45
count ← 0
while x > 0
  count ← count + (x mod 2)
  x ← floor(x / 2)
endwhile
return count' AND explanation='45 の2進表現は 101101。1の数は 4 個なので count=4。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】正整数 58 を2進表現したとき，1のビット数を次の手順で数える。count はいくつになるか。

x ← 58
count ← 0
while x > 0
  count ← count + (x mod 2)
  x ← floor(x / 2)
endwhile
return count', explanation='58 の2進表現は 111010。1の数は 4 個なので count=4。
中文解析：每轮用mod 2取得最低位并累加，然后把x除以2向下取整。直到x为0时，count等于原数二进制中1的个数。' WHERE id='fe-growth1-b-algo-020' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】正整数 58 を2進表現したとき，1のビット数を次の手順で数える。count はいくつになるか。

x ← 58
count ← 0
while x > 0
  count ← count + (x mod 2)
  x ← floor(x / 2)
endwhile
return count' AND explanation='58 の2進表現は 111010。1の数は 4 個なので count=4。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】ユークリッド互除法で 84 と 30 の最大公約数を求める。剰余演算 mod が行われる回数はどれか。

a ← 84, b ← 30
count ← 0
while b ≠ 0
  r ← a mod b
  a ← b, b ← r
  count ← count + 1
endwhile
return count', explanation='84 mod 30=24 → 30 mod 24=6 → 24 mod 6=0。mod を 3 回実行して終了する。
中文解析：每轮只计算一次a mod b，再把(a,b)更新为(b,余数)。余数为0的最后一轮仍需计数，随后b为0才退出。' WHERE id='fe-growth1-b-algo-021' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】ユークリッド互除法で 84 と 30 の最大公約数を求める。剰余演算 mod が行われる回数はどれか。

a ← 84, b ← 30
count ← 0
while b ≠ 0
  r ← a mod b
  a ← b, b ← r
  count ← count + 1
endwhile
return count' AND explanation='84 mod 30=24 → 30 mod 24=6 → 24 mod 6=0。mod を 3 回実行して終了する。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】ユークリッド互除法で 77 と 28 の最大公約数を求める。剰余演算 mod が行われる回数はどれか。

a ← 77, b ← 28
count ← 0
while b ≠ 0
  r ← a mod b
  a ← b, b ← r
  count ← count + 1
endwhile
return count', explanation='77 mod 28=21 → 28 mod 21=7 → 21 mod 7=0。mod を 3 回実行して終了する。
中文解析：每轮只计算一次a mod b，再把(a,b)更新为(b,余数)。余数为0的最后一轮仍需计数，随后b为0才退出。' WHERE id='fe-growth1-b-algo-022' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】ユークリッド互除法で 77 と 28 の最大公約数を求める。剰余演算 mod が行われる回数はどれか。

a ← 77, b ← 28
count ← 0
while b ≠ 0
  r ← a mod b
  a ← b, b ← r
  count ← count + 1
endwhile
return count' AND explanation='77 mod 28=21 → 28 mod 21=7 → 21 mod 7=0。mod を 3 回実行して終了する。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】二重ループ内で count を1増やす処理は何回実行されるか。

count ← 0
for i を 1 から 5 まで増やす
  for j を 1 から i まで増やす
    count ← count + 1
  endfor
endfor
return count', explanation='内側は i ごとに i 回実行される。1+2+…+5 = 5×6/2 = 15。
中文解析：外层i依次增加，内层分别执行1、2、…、n次，所以总次数为n(n+1)/2，而不是n²。' WHERE id='fe-growth1-b-algo-023' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】二重ループ内で count を1増やす処理は何回実行されるか。

count ← 0
for i を 1 から 5 まで増やす
  for j を 1 から i まで増やす
    count ← count + 1
  endfor
endfor
return count' AND explanation='内側は i ごとに i 回実行される。1+2+…+5 = 5×6/2 = 15。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】二重ループ内で count を1増やす処理は何回実行されるか。

count ← 0
for i を 1 から 8 まで増やす
  for j を 1 から i まで増やす
    count ← count + 1
  endfor
endfor
return count', explanation='内側は i ごとに i 回実行される。1+2+…+8 = 8×9/2 = 36。
中文解析：外层i依次增加，内层分别执行1、2、…、n次，所以总次数为n(n+1)/2，而不是n²。' WHERE id='fe-growth1-b-algo-024' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】二重ループ内で count を1増やす処理は何回実行されるか。

count ← 0
for i を 1 から 8 まで増やす
  for j を 1 から i まで増やす
    count ← count + 1
  endfor
endfor
return count' AND explanation='内側は i ごとに i 回実行される。1+2+…+8 = 8×9/2 = 36。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】長さ 3 の連続する部分配列の和の最大値を求める。表示される値はどれか。

a ← {3, 1, 7, 2, 6, 4}
best ← -∞
for i を 1 から 4 まで増やす
  s ← a[i] から a[i+2] までの合計
  best ← max(best,s)
endfor
return best', explanation='各開始位置の連続窓を順に調べる。各窓の和は {11, 10, 15, 12} で，最大は 15。
中文解析：对每一个合法起点，计算给定固定长度窗口内的和并更新最大值。窗口可以重叠，最后一个合法起点也要检查。' WHERE id='fe-growth1-b-algo-025' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】長さ 3 の連続する部分配列の和の最大値を求める。表示される値はどれか。

a ← {3, 1, 7, 2, 6, 4}
best ← -∞
for i を 1 から 4 まで増やす
  s ← a[i] から a[i+2] までの合計
  best ← max(best,s)
endfor
return best' AND explanation='各開始位置の連続窓を順に調べる。各窓の和は {11, 10, 15, 12} で，最大は 15。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】長さ 2 の連続する部分配列の和の最大値を求める。表示される値はどれか。

a ← {2, 8, 1, 5, 4, 9, 3}
best ← -∞
for i を 1 から 6 まで増やす
  s ← a[i] から a[i+1] までの合計
  best ← max(best,s)
endfor
return best', explanation='各開始位置の連続窓を順に調べる。各窓の和は {10, 9, 6, 9, 13, 12} で，最大は 13。
中文解析：对每一个合法起点，计算给定固定长度窗口内的和并更新最大值。窗口可以重叠，最后一个合法起点也要检查。' WHERE id='fe-growth1-b-algo-026' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】長さ 2 の連続する部分配列の和の最大値を求める。表示される値はどれか。

a ← {2, 8, 1, 5, 4, 9, 3}
best ← -∞
for i を 1 から 6 まで増やす
  s ← a[i] から a[i+1] までの合計
  best ← max(best,s)
endfor
return best' AND explanation='各開始位置の連続窓を順に調べる。各窓の和は {10, 9, 6, 9, 13, 12} で，最大は 13。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】次の再帰関数 f に整数 4 を渡す。返り値はどれか。

f(0) = 1
f(k) = 2 × f(k-1) + 1 （k ≥ 1）
return f(4)', explanation='初期値から漸化式を順に計算する。f(0) から順に {1, 3, 7, 15, 31} となり，f(4)=31。
中文解析：从明确的初始值f(0)出发，每一步按f(k)=2f(k−1)+1递推。必须先求前一项，再计算当前项。' WHERE id='fe-growth1-b-algo-027' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】次の再帰関数 f に整数 4 を渡す。返り値はどれか。

f(0) = 1
f(k) = 2 × f(k-1) + 1 （k ≥ 1）
return f(4)' AND explanation='初期値から漸化式を順に計算する。f(0) から順に {1, 3, 7, 15, 31} となり，f(4)=31。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】次の再帰関数 f に整数 6 を渡す。返り値はどれか。

f(0) = 1
f(k) = 2 × f(k-1) + 1 （k ≥ 1）
return f(6)', explanation='初期値から漸化式を順に計算する。f(0) から順に {1, 3, 7, 15, 31, 63, 127} となり，f(6)=127。
中文解析：从明确的初始值f(0)出发，每一步按f(k)=2f(k−1)+1递推。必须先求前一项，再计算当前项。' WHERE id='fe-growth1-b-algo-028' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】次の再帰関数 f に整数 6 を渡す。返り値はどれか。

f(0) = 1
f(k) = 2 × f(k-1) + 1 （k ≥ 1）
return f(6)' AND explanation='初期値から漸化式を順に計算する。f(0) から順に {1, 3, 7, 15, 31, 63, 127} となり，f(6)=127。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】長さ 7 の空のハッシュ表に {10, 17, 24, 31} を順に格納する。h(x)=x mod 7，衝突時は次の添字を空きが見つかるまで1ずつ調べる（線形探索）。空きでない添字を調べた回数の合計はどれか。

table ← 長さ 7 の空配列（添字0から）
collisions ← 0
for key in {10, 17, 24, 31}
  pos ← key mod 7
  while table[pos] が使用中
    collisions ← collisions + 1
    pos ← (pos + 1) mod 7
  endwhile
  table[pos] ← key
endfor
return collisions', explanation='10→3（衝突0）、17→4（衝突1）、24→5（衝突2）、31→6（衝突3）。衝突した回数は合計 6 回。
中文解析：空表的下标从0开始，冲突计数从0开始。每检查一个已占用位置就加1，再循环向后探测；找到空位本身不计作冲突。' WHERE id='fe-growth1-b-algo-029' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】長さ 7 の空のハッシュ表に {10, 17, 24, 31} を順に格納する。h(x)=x mod 7，衝突時は次の添字を空きが見つかるまで1ずつ調べる（線形探索）。空きでない添字を調べた回数の合計はどれか。

for key in {10, 17, 24, 31}
  pos ← key mod 7
  while table[pos] が使用中
    collisions ← collisions + 1
    pos ← (pos + 1) mod 7
  endwhile
  table[pos] ← key
endfor
return collisions' AND explanation='10→3（衝突0）、17→4（衝突1）、24→5（衝突2）、31→6（衝突3）。衝突した回数は合計 6 回。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】長さ 8 の空のハッシュ表に {9, 13, 17, 21, 25} を順に格納する。h(x)=x mod 8，衝突時は次の添字を空きが見つかるまで1ずつ調べる（線形探索）。空きでない添字を調べた回数の合計はどれか。

table ← 長さ 8 の空配列（添字0から）
collisions ← 0
for key in {9, 13, 17, 21, 25}
  pos ← key mod 8
  while table[pos] が使用中
    collisions ← collisions + 1
    pos ← (pos + 1) mod 8
  endwhile
  table[pos] ← key
endfor
return collisions', explanation='9→1（衝突0）、13→5（衝突0）、17→2（衝突1）、21→6（衝突1）、25→3（衝突2）。衝突した回数は合計 4 回。
中文解析：空表的下标从0开始，冲突计数从0开始。每检查一个已占用位置就加1，再循环向后探测；找到空位本身不计作冲突。' WHERE id='fe-growth1-b-algo-030' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】長さ 8 の空のハッシュ表に {9, 13, 17, 21, 25} を順に格納する。h(x)=x mod 8，衝突時は次の添字を空きが見つかるまで1ずつ調べる（線形探索）。空きでない添字を調べた回数の合計はどれか。

for key in {9, 13, 17, 21, 25}
  pos ← key mod 8
  while table[pos] が使用中
    collisions ← collisions + 1
    pos ← (pos + 1) mod 8
  endwhile
  table[pos] ← key
endfor
return collisions' AND explanation='9→1（衝突0）、13→5（衝突0）、17→2（衝突1）、21→6（衝突1）、25→3（衝突2）。衝突した回数は合計 4 回。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】集合 seen に要素を追加し，同じ値は一つにまとめる。次の処理の戻り値はどれか。

seen ← 空集合
for x in {2, 2, 3, 5, 3, 8, 2}
  seen に x を追加
endfor
return seen の要素数', explanation='集合は重複を保持しないため，重複を除いた値は {2, 3, 5, 8} の 4 種類となる。
中文解析：集合只保留不同的值。同一个数多次加入不会增加元素个数，最后返回去重后的种类数。' WHERE id='fe-growth1-b-algo-031' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】集合 seen に要素を追加し，同じ値は一つにまとめる。次の処理の戻り値はどれか。

seen ← 空集合
for x in {2, 2, 3, 5, 3, 8, 2}
  seen に x を追加
endfor
return seen の要素数' AND explanation='集合は重複を保持しないため，重複を除いた値は {2, 3, 5, 8} の 4 種類となる。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】集合 seen に要素を追加し，同じ値は一つにまとめる。次の処理の戻り値はどれか。

seen ← 空集合
for x in {4, 6, 4, 7, 7, 9, 10, 6}
  seen に x を追加
endfor
return seen の要素数', explanation='集合は重複を保持しないため，重複を除いた値は {4, 6, 7, 9, 10} の 5 種類となる。
中文解析：集合只保留不同的值。同一个数多次加入不会增加元素个数，最后返回去重后的种类数。' WHERE id='fe-growth1-b-algo-032' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】集合 seen に要素を追加し，同じ値は一つにまとめる。次の処理の戻り値はどれか。

seen ← 空集合
for x in {4, 6, 4, 7, 7, 9, 10, 6}
  seen に x を追加
endfor
return seen の要素数' AND explanation='集合は重複を保持しないため，重複を除いた値は {4, 6, 7, 9, 10} の 5 種類となる。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】隣り合う値が直前より厳密に大きい場合だけ連続長を増やし，最大長を求める。結果はいくつか。

a ← {1, 3, 5, 2, 4, 6, 7, 1}
current ← 1, best ← 1
for i を 2 から 8 まで増やす
  if a[i] > a[i-1] then current ← current + 1
  else current ← 1
  best ← max(best,current)
endfor
return best', explanation='連続して増加する最長部分列の長さは 4。途中で増加が止まると current は1へ戻る。
中文解析：只有当前值严格大于前一值才延长连续段，否则当前长度重置为1。求的是连续上升段，不是可以跳过元素的最长上升子序列。' WHERE id='fe-growth1-b-algo-033' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】隣り合う値が直前より厳密に大きい場合だけ連続長を増やし，最大長を求める。結果はいくつか。

a ← {1, 3, 5, 2, 4, 6, 7, 1}
current ← 1, best ← 1
for i を 2 から 8 まで増やす
  if a[i] > a[i-1] then current ← current + 1
  else current ← 1
  best ← max(best,current)
endfor
return best' AND explanation='連続して増加する最長部分列の長さは 4。途中で増加が止まると current は1へ戻る。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】隣り合う値が直前より厳密に大きい場合だけ連続長を増やし，最大長を求める。結果はいくつか。

a ← {8, 9, 2, 3, 4, 1, 5, 6, 7, 8}
current ← 1, best ← 1
for i を 2 から 10 まで増やす
  if a[i] > a[i-1] then current ← current + 1
  else current ← 1
  best ← max(best,current)
endfor
return best', explanation='連続して増加する最長部分列の長さは 5。途中で増加が止まると current は1へ戻る。
中文解析：只有当前值严格大于前一值才延长连续段，否则当前长度重置为1。求的是连续上升段，不是可以跳过元素的最长上升子序列。' WHERE id='fe-growth1-b-algo-034' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】隣り合う値が直前より厳密に大きい場合だけ連続長を増やし，最大長を求める。結果はいくつか。

a ← {8, 9, 2, 3, 4, 1, 5, 6, 7, 8}
current ← 1, best ← 1
for i を 2 から 10 まで増やす
  if a[i] > a[i-1] then current ← current + 1
  else current ← 1
  best ← max(best,current)
endfor
return best' AND explanation='連続して増加する最長部分列の長さは 5。途中で増加が止まると current は1へ戻る。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】各品物は高々1個だけ選べる。重さ合計を 5 以下にし，価値の合計が最大になるよう選んだときの最大価値はどれか。

品物の重さ ← {2, 3, 4}
品物の価値 ← {4, 5, 7}
容量 ← 5
全ての品物の部分集合を調べ，重さが容量以下なら価値を比較して最大値を返す。', explanation='全組合せを比較する。最良は品物番号 {1, 2} を選択し，合計価値 9，重量は容量以下。
中文解析：每件物品最多选一次。枚举所有子集，排除总重量超过容量的组合，再在其余组合中比较总价值。' WHERE id='fe-growth1-b-algo-035' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】各品物は高々1個だけ選べる。重さ合計を 5 以下にし，価値の合計が最大になるよう選んだときの最大価値はどれか。

品物の重さ ← {2, 3, 4}
品物の価値 ← {4, 5, 7}
容量 ← 5
全ての品物の部分集合を調べ，重さが容量以下なら価値を比較して最大値を返す。' AND explanation='全組合せを比較する。最良は品物番号 {1, 2} を選択し，合計価値 9，重量は容量以下。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】各品物は高々1個だけ選べる。重さ合計を 5 以下にし，価値の合計が最大になるよう選んだときの最大価値はどれか。

品物の重さ ← {1, 3, 4}
品物の価値 ← {2, 5, 6}
容量 ← 5
全ての品物の部分集合を調べ，重さが容量以下なら価値を比較して最大値を返す。', explanation='全組合せを比較する。最良は品物番号 {1, 3} を選択し，合計価値 8，重量は容量以下。
中文解析：每件物品最多选一次。枚举所有子集，排除总重量超过容量的组合，再在其余组合中比较总价值。' WHERE id='fe-growth1-b-algo-036' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】各品物は高々1個だけ選べる。重さ合計を 5 以下にし，価値の合計が最大になるよう選んだときの最大価値はどれか。

品物の重さ ← {1, 3, 4}
品物の価値 ← {2, 5, 6}
容量 ← 5
全ての品物の部分集合を調べ，重さが容量以下なら価値を比較して最大値を返す。' AND explanation='全組合せを比較する。最良は品物番号 {1, 3} を選択し，合計価値 8，重量は容量以下。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】選択ソートの最初の1回だけ行った後の a[1] はどれか。配列番号は1から始まる。

a ← {9, 4, 6, 1, 8}
最小の値がある位置 m を探す
a[1] と a[m] を交換する
return a[1]', explanation='最小要素 1 を最初の要素と交換すると {1, 4, 6, 9, 8}。a[1]=1。
中文解析：选择排序第一轮寻找整个未排序区间的最小值，与首元素交换。因此第一轮结束后首元素必为全数组最小值。' WHERE id='fe-growth1-b-algo-037' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】選択ソートの最初の1回だけ行った後の a[1] はどれか。配列番号は1から始まる。

a ← {9, 4, 6, 1, 8}
最小の値がある位置 m を探す
a[1] と a[m] を交換する
return a[1]' AND explanation='最小要素 1 を最初の要素と交換すると {1, 4, 6, 9, 8}。a[1]=1。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】選択ソートの最初の1回だけ行った後の a[1] はどれか。配列番号は1から始まる。

a ← {7, 3, 10, 5, 2}
最小の値がある位置 m を探す
a[1] と a[m] を交換する
return a[1]', explanation='最小要素 2 を最初の要素と交換すると {2, 3, 10, 5, 7}。a[1]=2。
中文解析：选择排序第一轮寻找整个未排序区间的最小值，与首元素交换。因此第一轮结束后首元素必为全数组最小值。' WHERE id='fe-growth1-b-algo-038' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】選択ソートの最初の1回だけ行った後の a[1] はどれか。配列番号は1から始まる。

a ← {7, 3, 10, 5, 2}
最小の値がある位置 m を探す
a[1] と a[m] を交換する
return a[1]' AND explanation='最小要素 2 を最初の要素と交換すると {2, 3, 10, 5, 7}。a[1]=2。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】文字列中でパターンの一致開始位置を1文字ずつずらして確認する。重なり合う一致も数えた場合，件数はいくつか。

text ← "ABABAABA"
pattern ← "ABA"
count ← 0
for i を 1 から 6 まで増やす
  if text の i 文字目からの3文字が pattern と一致したら count を1増やす
endfor
return count', explanation='一致開始位置（1から数える）は {1, 3, 6}。重複していても数えるので計 3 件。
中文解析：计数器从0开始，每次只把起点右移一个字符，逐一检查长度等于模式串的片段。允许重叠的匹配，不能在命中后直接跳过整个模式长度。' WHERE id='fe-growth1-b-algo-039' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】文字列中でパターンの一致開始位置を1文字ずつずらして確認する。重なり合う一致も数えた場合，件数はいくつか。

text ← "ABABAABA"
pattern ← "ABA"
for i を 1 から 6 まで増やす
  if text の i 文字目からの3文字が pattern と一致したら count を1増やす
endfor
return count' AND explanation='一致開始位置（1から数える）は {1, 3, 6}。重複していても数えるので計 3 件。';
UPDATE questions SET prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】文字列中でパターンの一致開始位置を1文字ずつずらして確認する。重なり合う一致も数えた場合，件数はいくつか。

text ← "AAAAABA"
pattern ← "AA"
count ← 0
for i を 1 から 6 まで増やす
  if text の i 文字目からの2文字が pattern と一致したら count を1増やす
endfor
return count', explanation='一致開始位置（1から数える）は {1, 2, 3, 4}。重複していても数えるので計 4 件。
中文解析：计数器从0开始，每次只把起点右移一个字符，逐一检查长度等于模式串的片段。允许重叠的匹配，不能在命中后直接跳过整个模式长度。' WHERE id='fe-growth1-b-algo-040' AND track_id='exam-fe' AND source_type='generated' AND prompt='【知学オリジナル・科目B】【知学オリジナル・FE 科目B】文字列中でパターンの一致開始位置を1文字ずつずらして確認する。重なり合う一致も数えた場合，件数はいくつか。

text ← "AAAAABA"
pattern ← "AA"
for i を 1 から 6 まで増やす
  if text の i 文字目からの2文字が pattern と一致したら count を1増やす
endfor
return count' AND explanation='一致開始位置（1から数える）は {1, 2, 3, 4}。重複していても数えるので計 4 件。';
UPDATE questions SET source_reference='知学オリジナル練習（IPA公式過去問ではありません）。原登録バッチの作成手法は未記録。出典・内容は品質レビュー対象。' WHERE track_id='exam-sg' AND source_type='generated' AND COALESCE(TRIM(source_reference),'')='';
