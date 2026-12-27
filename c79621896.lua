--デーモンの根源
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：这张卡在手卡存在的场合，把这张卡以外的自己的手卡·场上1只「恶魔」怪兽解放才能发动。这张卡特殊召唤。
-- ②：这张卡召唤·特殊召唤的场合才能发动。从自己的手卡·卡组·墓地把1只攻击力2500的恶魔族·6星怪兽特殊召唤。
-- ③：自己场上有「恶魔召唤」存在，对方把怪兽的效果发动时才能发动。那个发动无效并破坏。
local s,id,o=GetID()
-- 初始化函数：注册「恶魔召唤」卡名记述以及①（手卡解放起动特招）、②（召唤·特招成功诱发选发从手卡/卡组/墓地特招）、③（场上有「恶魔召唤」时康对方怪兽效果发动并破坏）共三个效果。
function s.initial_effect(c)
	-- 记录这张卡效果文本中记述了「恶魔召唤」（70781052）的卡名。
	aux.AddCodeList(c,70781052)
	-- 对应效果原文：“这个卡名的①②③的效果1回合各能使用1次。①：这张卡在手卡存在的场合，把这张卡以外的自己的手卡·场上1只「恶魔」怪兽解放才能发动。这张卡特殊召唤。”
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"这张卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 对应效果原文：“这个卡名的①②③的效果1回合各能使用1次。②：这张卡召唤·特殊召唤的场合才能发动。从自己的手卡·卡组·墓地把1只攻击力2500的恶魔族·6星怪兽特殊召唤。”（e3 克隆此效果以覆盖特殊召唤成功时。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	-- 对应效果原文：“这个卡名的①②③的效果1回合各能使用1次。③：自己场上有「恶魔召唤」存在，对方把怪兽的效果发动时才能发动。那个发动无效并破坏。”
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"无效并破坏"
	e4:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id+o*2)
	e4:SetCondition(s.negcon)
	e4:SetTarget(s.negtg)
	e4:SetOperation(s.negop)
	c:RegisterEffect(e4)
end
-- 过滤函数：筛选可作为效果①解放代价的「恶魔」字段（0x45）怪兽，并确认解放该怪兽后自己主要怪兽区有空位。
function s.cfilter(c,tp)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x45)
		-- 检查将候选怪兽 c 解放离场后，自己主要怪兽区是否至少有1个可用空位（防止场上满格解放后无处特殊召唤）。
		and Duel.GetMZoneCount(tp,c)>0
end
-- 效果①的发动代价函数：检查并让玩家从手卡·场上（不含自身）选择解放1只「恶魔」怪兽。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己场上与手卡（不含这张卡自身 c，第5参数 true 表示包含手卡）是否存在至少1只满足 cfilter 且可因代价（REASON_COST）解放的怪兽。
	if chk==0 then return Duel.CheckReleaseGroupEx(tp,s.cfilter,1,REASON_COST,true,c,tp) end
	-- 向玩家发送选择提示信息“请选择要解放的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 让玩家从自己场上·手卡（不含这张卡自身）选择1只满足 cfilter 的可解放怪兽。
	local g=Duel.SelectReleaseGroupEx(tp,s.cfilter,1,1,REASON_COST,true,c,tp)
	-- 将所选怪兽作为发动代价解放。
	Duel.Release(g,REASON_COST)
end
-- 效果①的目标函数：确认这张卡自身可以特殊召唤，并登记特殊召唤操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：本次效果预计特殊召唤这张卡本身（数量1）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 效果①的处理函数：若这张卡仍与当前连锁关联，则将其以表侧表示特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将这张卡以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤函数：筛选攻击力2500、恶魔族、6星且可以特殊召唤的怪兽。
function s.spfilter2(c,e,tp)
	return c:IsAttack(2500) and c:IsRace(RACE_FIEND) and c:IsLevel(6) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的目标函数：确认自己怪兽区有空位且手卡·卡组·墓地中存在符合 spfilter2 的怪兽。
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己怪兽区有至少1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己手卡·卡组·墓地中存在至少1只可特殊召唤的攻击力2500的恶魔族·6星怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己手卡·卡组·墓地特殊召唤1只怪兽（具体对象未确定）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
end
-- 效果②的处理函数：复核格子后从手卡·卡组·墓地选1只攻击力2500的恶魔族·6星怪兽表侧表示特殊召唤。
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时复核自己怪兽区是否仍有空位，没有则中止特殊召唤。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向玩家发送选择提示信息“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己手卡·卡组·墓地选择1只符合条件（且墓地卡不受王家长眠之谷阻拦）的怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter2),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤函数：筛选表侧表示且卡号为70781052（「恶魔召唤」）的卡。
function s.cfilter1(c)
	return c:IsFaceup() and c:IsCode(70781052)
end
-- 效果③的发动条件函数：确认是对方发动了怪兽效果、该连锁发动可被无效，且自己场上有表侧表示的「恶魔召唤」存在。
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断连锁发动者为对方、发动的是怪兽效果且该发动可被无效。【诊断 YGO104 核实：非真实缺陷/防御性风格建议】查 ocgcore/processor.cpp:4286，EVENT_CHAINING 固定将 clit.triggering_player 作为 rp 传入，发动玩家只可能是 0 或 1，绝不会是 PLAYER_NONE，因此此处 rp~=tp 与 rp==1-tp 运行结果完全等价；仅在涉及可能为 PLAYER_NONE 的 reason_player 等场合才必须用 ==1-tp。
	return rp~=tp and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev)
		-- 检查自己场上（含魔陷区）是否存在表侧表示的「恶魔召唤」（70781052）。
		and Duel.IsExistingMatchingCard(s.cfilter1,tp,LOCATION_ONFIELD,0,1,nil)
end
-- 效果③的目标函数：始终允许发动并登记无效发动（及满足可破坏且关联条件时的破坏）操作信息。
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：本次效果预计使连锁对象 eg 的发动无效。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 当发动效果的卡仍与该效果关联且可被破坏时，设置预计破坏 eg 的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 效果③的处理函数：使对方的怪兽效果发动无效，若成功且对方卡片仍与该连锁关联，则将其破坏。
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试使编号为 ev 的连锁发动无效；若无效成功且该卡仍与该连锁关联，则继续执行破坏。
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToChain(ev) then
		-- 将被无效发动的怪兽卡以效果原因破坏。
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
