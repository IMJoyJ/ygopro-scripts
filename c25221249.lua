--B・F・N
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：自己的「蜂军」怪兽被选择作为攻击对象时才能发动。从手卡·卡组把1只「蜂军」怪兽特殊召唤，给这张卡放置1个指示物。那之后，战斗阶段结束。
-- ②：结束阶段，有指示物2个以上放置的这张卡送去墓地。
function c25221249.initial_effect(c)
	-- 开启全局标记GLOBALFLAG_SELF_TOGRAVE，启用不入连锁的自我送墓效果(EFFECT_SELF_TOGRAVE)检测，供②效果使用
	Duel.EnableGlobalFlag(GLOBALFLAG_SELF_TOGRAVE)
	c:EnableCounterPermit(0x51)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次。①：自己的「蜂军」怪兽被选择作为攻击对象时才能发动。从手卡·卡组把1只「蜂军」怪兽特殊召唤，给这张卡放置1个指示物。那之后，战斗阶段结束。（注：activate第47行漏了LOCATION_HAND且第48行AddCounter返回值判定恒真，见对应行缺陷说明）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BE_BATTLE_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,25221249)
	e2:SetCondition(c25221249.condition)
	e2:SetTarget(c25221249.target)
	e2:SetOperation(c25221249.activate)
	c:RegisterEffect(e2)
	-- ②：结束阶段，有指示物2个以上放置的这张卡送去墓地。（通过不入连锁的EFFECT_SELF_TOGRAVE实现）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetCode(EFFECT_SELF_TOGRAVE)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(c25221249.tgcon)
	c:RegisterEffect(e3)
end
-- ①效果发动条件：被选择为攻击对象的怪兽属于自己控制、表侧表示且卡名含有「蜂军」(0x12f)
function c25221249.condition(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	return tc:IsControler(tp) and tc:IsFaceup() and tc:IsSetCard(0x12f)
end
-- ①效果过滤条件：卡名含有「蜂军」(0x12f)且能被本效果正规特殊召唤的怪兽
function c25221249.filter(c,e,tp)
	return c:IsSetCard(0x12f) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果发动检测：确认自身能放置1个指示物、有可用怪兽格，且手卡·卡组存在符合条件的「蜂军」怪兽
function c25221249.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测（前半）：确认玩家能给这张卡放置1个0x51指示物且自己主要怪兽区至少有1个空位
	if chk==0 then return Duel.IsCanAddCounter(tp,0x51,1,e:GetHandler()) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动条件检测（后半）：确认自己卡组或手卡存在至少1只符合条件的「蜂军」怪兽
		and Duel.IsExistingMatchingCard(c25221249.filter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记本次连锁将从自己卡组或手卡特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_HAND)
end
-- ①效果处理：尝试特殊召唤「蜂军」怪兽、给这张卡放1个指示物，之后中断处理并结束战斗阶段（注：第47、48行存在两处真缺陷）
function c25221249.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次确认自己场上仍有可用怪兽格，否则直接结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 【脚本缺陷(YGO359)】target(第41行)和SetOperationInfo(第42行)均包含LOCATION_DECK+LOCATION_HAND，但此处仅查询LOCATION_DECK漏掉了LOCATION_HAND，导致无法按卡文从手卡特殊召唤，且仅手卡有「蜂军」卡组没有时能发动却空发；应改为LOCATION_DECK+LOCATION_HAND
	local g=Duel.SelectMatchingCard(tp,c25221249.filter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	-- 【脚本缺陷(LUA109)】Card.AddCounter在ocgcore/libcard.cpp:2957返回布尔值而非整数，Lua中false~=0恒为true，导致即使放置指示物失败也会继续执行BreakEffect并结束战斗阶段；应去掉~=0直接写and e:GetHandler():AddCounter(0x51,1)
	if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)~=0 and e:GetHandler():AddCounter(0x51,1)~=0 then
		-- 中断当前效果处理（那之后），使结束战斗阶段与特殊召唤/放置指示物视为不同时处理
		Duel.BreakEffect()
		-- 跳过对方的战斗阶段（重置于战斗步骤），使本次战斗阶段直接结束
		Duel.SkipPhase(1-tp,PHASE_BATTLE,RESET_PHASE+PHASE_BATTLE_STEP,1)
	end
end
-- ②效果自我送墓条件：检查当前是否处于结束阶段且这张卡上放置的0x51指示物达到2个以上
function c25221249.tgcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判定当前阶段为结束阶段(PHASE_END)且自身指示物(0x51)数量>=2
	return Duel.GetCurrentPhase()==PHASE_END and c:GetCounter(0x51)>=2
end
