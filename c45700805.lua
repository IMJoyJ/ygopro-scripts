--プラズマ戦士エイトム
-- 效果：
-- 这个卡名在规则上也当作「磁石战士」卡使用。这张卡不能通常召唤。「等离子战士 原子八雷王」1回合1次在把自己场上1只7星以上的怪兽解放的场合才能从手卡·墓地特殊召唤。
-- ①：1回合1次，把除「等离子战士 原子八雷王」外的1只「磁石战士」怪兽从卡组送去墓地才能发动。这个回合，这张卡的原本攻击力变成1500，可以直接攻击。
local s,id,o=GetID()
-- 初始化卡片效果：设定复苏限制，注册禁止通常召唤条件（e0）、手卡/墓地解放特殊召唤手续（e1）以及堆墓变攻并获得直接攻击能力的起动效果（e2）。注：卡片文本「这个卡名在规则上也当作「磁石战士」卡使用」由数据库字段/setcode 实现
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	c:RegisterEffect(e0)
	-- 「等离子战士 原能」1回合1次在把自己场上1只7星以上的怪兽解放的场合才能从手卡·墓地特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	-- 【真实缺陷 / YGO313】固有特殊召唤手续 e1（EFFECT_SPSUMMON_PROC）缺少 EFFECT_FLAG_CANNOT_DISABLE 标志。官方裁定明确该特殊召唤手順不作为效果处理。核对 ocgcore 源码有两处实质影响：1) card.cpp:2531-2545 的 set_special_summon_status 仅在同时具备 EFFECT_FLAG_CANNOT_DISABLE 和 EFFECT_FLAG_UNCOPYABLE 时才清空 spsummon.reason_effect/reason_player，否则会误记录为被效果 e1 特召；2) effect.cpp:117 在卡片处于 STATUS_DISABLED（如墓穴的指名者等赋予无效）时会误禁该特召手续。正确做法：改为 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)。
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ①：1回合1次，把除「等离子战士 原能」外的1只「磁石战士」怪兽从卡组送去墓地才能发动。这个回合，这张卡的原本攻击力变成1500，可以直接攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"直接攻击"
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCost(s.datcost)
	e2:SetTarget(s.dattg)
	e2:SetOperation(s.datop)
	c:RegisterEffect(e2)
end
-- 解放素材过滤条件：等级在 7 星以上，且解放该怪兽后自己怪兽区至少腾出 1 个可用格子
function s.cfilter(c,tp)
	return c:IsLevelAbove(7)
		-- 检查解放指定怪兽 c 后，自己怪兽区可用的空位数量是否大于 0
		and Duel.GetMZoneCount(tp,c)>0
end
-- 特殊召唤手续可用性检查：自身为 nil 时返回 true，否则检查自己场上是否存在可为特殊召唤而解放的 7 星以上怪兽（且腾出格子）
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 使用 CheckReleaseGroupEx 检查自己场上（不含手卡，use_hand=false）是否存在至少 1 只满足 s.cfilter 的可解放怪兽
	return Duel.CheckReleaseGroupEx(tp,s.cfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 特殊召唤手续的素材选择阶段：从自己场上可解放怪兽中筛选 7 星以上且能腾出格子的怪兽，供玩家选择 1 只并存入 LabelObject（支持取消）
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己场上（不含手卡）可用于特殊召唤解放的卡片组，并按 s.cfilter 过滤
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(s.cfilter,nil,tp)
	-- 向玩家发出提示信息：请选择要解放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 特殊召唤手续的执行阶段：取出已选定的怪兽并作为特殊召唤手续解放
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local rc=e:GetLabelObject()
	-- 以 REASON_SPSUMMON 原因解放已选定的怪兽
	Duel.Release(rc,REASON_SPSUMMON)
end
-- 发动代价过滤条件：卡名字段含「磁石战士」（0xe9 或 0x2066）的怪兽，不是同名卡，且可作为代价送去墓地
function s.costfilter(c)
	return c:IsSetCard(0xe9,0x2066) and c:IsType(TYPE_MONSTER) and not c:IsCode(id) and c:IsAbleToGraveAsCost()
end
-- 效果①的发动代价：确认卡组存在符合条件的「磁石战士」怪兽，选择 1 只并作为代价送去墓地
function s.datcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动代价预检：检查自己卡组是否存在至少 1 张符合条件的「磁石战士」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向玩家发出提示信息：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己卡组选择 1 张符合条件的「磁石战士」怪兽
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 以代价原因（REASON_COST）将所选怪兽送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 效果①的发动检测：自身原本攻击力不等于 1500，或者尚未拥有直接攻击效果时可发动
function s.dattg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:GetBaseAttack()~=1500 or not c:IsHasEffect(EFFECT_DIRECT_ATTACK) end
end
-- 效果①的处理函数：若自身仍与当前连锁有联系且为表侧表示，则将原本攻击力设为 1500 并赋予直接攻击能力，均持续到回合结束（注：e1 缺少 RESET_DISABLE 见第 76 行诊断）
function s.datop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() and c:IsFaceup() then
		-- 这个回合，这张卡的原本攻击力变成1500（注：e1 第 76 行缺失 RESET_DISABLE，存在裁定缺陷）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_BASE_ATTACK)
		e1:SetValue(1500)
		-- 【真实缺陷 / YGO401】此处 e1 是自身发动效果仅作用于自身的原本攻击力变更效果（owner==handler==c），SetReset 未包含 RESET_DISABLE（对比紧邻的 e2 直接攻击效果设置了 EFFECT_FLAG_CANNOT_DISABLE）。依官方 FAQ 18191，自身效果赋予的自身攻守变化在怪兽效果被无效时会永久失效，不会在无效解除后恢复。ocgcore（field.cpp:2066）在 STATUS_DISABLED 时调用 reset(RESET_DISABLE, RESET_EVENT)，因缺少该标志，若回合内技能抽取等无效效果被提前解除，原本攻击力会错误回弹为 1500。正确做法：补充为 RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		-- 可以直接攻击。（持续到回合结束，并带有 EFFECT_FLAG_CANNOT_DISABLE 不会被无效）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DIRECT_ATTACK)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e2)
	end
end
