--トイ・ボックス
-- 效果：
-- ①：1回合1次，可以从以下效果选择1个发动。
-- ●从自己的手卡·卡组·怪兽区域（表侧表示）·墓地选原本卡名包含「玩具」的持有可以把自身当作魔法卡使用从手卡到魔法与陷阱区域盖放效果的最多2只怪兽当作魔法卡使用在自己的魔法与陷阱区域盖放。
-- ●自己的魔法与陷阱区域最多2张卡破坏。
-- ②：1回合1次，对方怪兽的攻击宣言时，把自己场上1张里侧表示卡送去墓地才能发动。那只对方怪兽破坏。
local s,id,o=GetID()
-- 初始化卡片效果：注册永续魔法允许发动效果e1，①效果的两个分支起动效果e2（盖放）与e3（破坏自己魔陷区卡，共享EFFECT_COUNT_CODE_SINGLE），以及②效果攻击宣言时诱发选发效果e4。【缺陷提示：第23-27行 e3 由 e2:Clone() 复制后漏调 e3:SetCategory(CATEGORY_DESTROY)，错误继承了 e2 的 CATEGORY_SSET】
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：1回合1次，可以从以下效果选择1个发动。●从自己的手卡·卡组·怪兽区域（表侧表示）·墓地选原本卡名包含「玩具」的持有可以把自身当作魔法卡使用从手卡到魔法与陷阱区域盖放效果的最多2只怪兽当作魔法卡使用在自己的魔法与陷阱区域盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"盖放怪兽"
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,EFFECT_COUNT_CODE_SINGLE)
	e2:SetTarget(s.sttg)
	e2:SetOperation(s.stop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetDescription(aux.Stringid(id,1))  --"破坏自己魔法陷阱区域的卡"
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
	-- ②：1回合1次，对方怪兽的攻击宣言时，把自己场上1张里侧表示卡送去墓地才能发动。那只对方怪兽破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_ATTACK_ANNOUNCE)
	e4:SetCountLimit(1)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCondition(s.dmcon)
	e4:SetCost(s.dmcost)
	e4:SetTarget(s.dmtg)
	e4:SetOperation(s.dmop)
	c:RegisterEffect(e4)
end
-- 盖放过滤条件：判断卡片是否为「玩具」怪兽、带有 set_as_spell 标记、为表侧或非场上里侧且能够盖放至魔法与陷阱区域
function s.stfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x1a8) and c:IsSSetable()
		and c.set_as_spell and c:IsFaceupEx()
end
-- e2发动检测：确认手卡·卡组·自己怪兽区域·墓地存在至少1只符合条件的「玩具」怪兽
function s.sttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡、卡组、怪兽区域及墓地中是否存在至少1只满足 s.stfilter 的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.stfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_MZONE+LOCATION_GRAVE,0,1,nil) end
end
-- e2效果处理：从手卡·卡组·自己怪兽区域（表侧）·墓地选择最多2只（不超过魔陷区空位数）符合条件的怪兽当作魔法卡盖放在自己魔法与陷阱区域
function s.stop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择要盖放的卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 计算本次最多可盖放的数量：取自己魔法与陷阱区域空位数与2的较小值
	local ct=math.min(Duel.GetLocationCount(tp,LOCATION_SZONE),2)
	-- 在受王家长眠之谷效果限制的过滤条件下，让玩家选择1至ct只符合条件的「玩具」怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.stfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_MZONE+LOCATION_GRAVE,0,1,ct,nil)
	-- 将选中的怪兽盖放至自己的魔法与陷阱区域
	Duel.SSet(tp,g)
end
-- 破坏过滤条件：判断卡片位于魔法与陷阱区域且序号小于5（不含场地区域）
function s.desfilter(c)
	return c:GetSequence()<5
end
-- e3发动检测与操作信息设置：发动时恒返回true，若自己魔陷区存在序号小于5的卡则声明破坏操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取自己魔法与陷阱区域内所有序号小于5的卡片组
	local g=Duel.GetMatchingGroup(s.desfilter,tp,LOCATION_SZONE,0,nil)
	if g:GetCount()>0 then
		-- 设置当前连锁的操作信息为破坏上述卡片组中的1张卡
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	end
end
-- e3效果处理：选择自己魔法与陷阱区域1至2张卡破坏。【缺陷提示：关联效果 e3 由 e2:Clone() 得到但未覆盖 SetCategory(CATEGORY_DESTROY)，仍错误保留 CATEGORY_SSET】
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己魔法与陷阱区域内所有序号小于5的卡片组
	local g=Duel.GetMatchingGroup(s.desfilter,tp,LOCATION_SZONE,0,nil)
	if g:GetCount()>0 then
		-- 向自己发送选择要破坏的卡片的提示消息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		local sg=g:Select(tp,1,2,nil)
		-- 以效果原因破坏选中的自己魔法与陷阱区域的卡。【静态诊断 YGO402 核实为真实脚本缺陷：e3 从 e2:Clone() 复制后遗漏了 e3:SetCategory(CATEGORY_DESTROY)，导致该破坏效果错误继承了 e2 的 CATEGORY_SSET 分类，依赖 SetCategory 判断破坏效果的场合会漏判】
		Duel.Destroy(sg,REASON_EFFECT)
	end
end
-- e4发动条件：判断当前是否为对方回合
function s.dmcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查发动玩家是否与当前回合玩家不同
	return tp~=Duel.GetTurnPlayer()
end
-- 代价过滤条件：判断卡片为里侧表示且能作为代价送去墓地
function s.cfilter(c,tp)
	return c:IsFacedown() and c:IsAbleToGraveAsCost()
end
-- e4发动代价：选择自己场上除这张卡自身外的1张里侧表示卡送去墓地
function s.dmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检测自己场上是否存在至少1张除这张卡外的可作为代价送去墓地的里侧表示卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,c,tp) end
	-- 向自己发送选择要送去墓地的卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己场上选择1张除这张卡外的里侧表示卡
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_ONFIELD,0,1,1,c,tp)
	-- 将选中的里侧表示卡作为代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- e4发动检测与操作信息设置：确认攻击怪兽仍在场上，将其设为对象并声明破坏操作信息
function s.dmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取当前正在宣言攻击的怪兽
	local ac=Duel.GetAttacker()
	if chk==0 then return ac:IsOnField() end
	-- 将攻击怪兽设置为当前连锁的对象（广义对象）
	Duel.SetTargetCard(ac)
	-- 设置当前连锁的操作信息为破坏该攻击怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,ac,1,0,0)
end
-- e4效果处理：若该攻击怪兽仍与本效果有联系、控制者为对方且为怪兽卡，则将其破坏
function s.dmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的第一个对象卡（即攻击怪兽）
	local ac=Duel.GetFirstTarget()
	if ac:IsRelateToEffect(e) and ac:IsControler(1-tp) and ac:IsType(TYPE_MONSTER) then
		-- 以效果原因破坏该对方攻击怪兽
		Duel.Destroy(ac,REASON_EFFECT)
	end
end
