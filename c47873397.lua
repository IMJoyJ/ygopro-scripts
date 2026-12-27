--トーテムポール
-- 效果：
-- ①：对方不能把自己场上的原本攻击力是0的岩石族怪兽作为效果的对象。
-- ②：对方怪兽的攻击宣言时才能发动1次。那次攻击无效，给这张卡放置1个指示物。
-- ③：这张卡有3个指示物放置的场合，这张卡送去墓地。
-- ④：自己墓地有攻击力0的岩石族怪兽3种类以上存在的场合，把墓地的这张卡除外才能发动。这个回合，对方受到的效果伤害变成2倍。
local s,id,o=GetID()
-- 初始化卡片效果：开启自我送墓全局标志、允许放置指示物（0x68），并注册永续陷阱的发动许可及①②③④四个效果
function s.initial_effect(c)
	-- 开启 GLOBALFLAG_SELF_TOGRAVE 全局标志，使不入连锁的自我送墓效果（EFFECT_SELF_TOGRAVE）能被引擎正常检查触发
	Duel.EnableGlobalFlag(GLOBALFLAG_SELF_TOGRAVE)
	c:EnableCounterPermit(0x68)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：对方不能把自己场上的原本攻击力是0的岩石族怪兽作为效果的对象。（【静态诊断/真实缺陷 YGO317】：e2 缺少 EFFECT_FLAG_IGNORE_IMMUNE，受陷阱全抗保护的怪兽将无法正常适用此取对象抗性。）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	-- 【静态诊断/真实缺陷 YGO317】：场地/永续类取对象抗性效果 e2（EFFECT_CANNOT_BE_EFFECT_TARGET）未设置 EFFECT_FLAG_IGNORE_IMMUNE。ocgcore 的 card::is_capable_be_effect_target 通过 filter_effect 收集该效果时会受卡片效果免疫影响，导致原本攻击力0且不受陷阱效果影响的岩石族怪兽无法正常获得该取对象抗性，应补充 e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)。
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_ONFIELD,0)
	e2:SetTarget(s.intg)
	-- 设置取对象抗性过滤值：aux.tgoval 仅允许自己（e:GetHandlerPlayer()）的效果以符合条件的怪兽为对象，禁止对方选为对象
	e2:SetValue(aux.tgoval)
	c:RegisterEffect(e2)
	-- ②：对方怪兽的攻击宣言时才能发动1次。那次攻击无效，给这张卡放置1个指示物。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_COUNTER)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(s.ncon)
	e3:SetTarget(s.ntg)
	e3:SetOperation(s.nop)
	c:RegisterEffect(e3)
	-- ③：这张卡有3个指示物放置的场合，这张卡送去墓地。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCode(EFFECT_SELF_TOGRAVE)
	e4:SetCondition(s.sdcon)
	c:RegisterEffect(e4)
	-- ④：自己墓地有攻击力0的岩石族怪兽3种类以上存在的场合，把墓地的这张卡除外才能发动。这个回合，对方受到的效果伤害变成2倍。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,0))
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetCode(EVENT_FREE_CHAIN)
	e5:SetRange(LOCATION_GRAVE)
	-- 效果④的发动代价函数：使用 aux.bfgcost 检查并将墓地的这张卡表侧除外作为代价
	e5:SetCost(aux.bfgcost)
	e5:SetCondition(s.ddcon)
	e5:SetOperation(s.ddop)
	c:RegisterEffect(e5)
end
-- 效果①适用对象筛选：检查卡片是否为表侧表示、原本攻击力为0且种族为岩石族
function s.intg(e,c)
	return c:IsFaceup() and c:GetBaseAttack()==0 and c:IsRace(RACE_ROCK)
end
-- 效果②发动条件：检查当前回合玩家是否为对方（对方怪兽攻击宣言时）
function s.ncon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合玩家不等于发动方控制者
	return Duel.GetTurnPlayer()~=tp
end
-- 效果②的对象处理函数：检查自身能否放置1个指示物（0x68），并登记放置指示物的操作信息
function s.ntg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanAddCounter(0x68,1) end
	-- 设置连锁操作信息：登记放置1个 0x68 指示物（CATEGORY_COUNTER）
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0x68)
end
-- 效果②的效果处理函数：无效本次攻击，若无效成功且这张卡仍与效果有联系，则给这张卡放置1个指示物
function s.nop(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试无效本次攻击，若攻击未能成功无效则直接终止处理不再放置指示物
	if not Duel.NegateAttack() then return end
	if e:GetHandler():IsRelateToEffect(e) then
		e:GetHandler():AddCounter(0x68,1)
	end
end
-- 效果③触发条件：检查这张卡上放置的 0x68 指示物数量是否等于3
function s.sdcon(e)
	return e:GetHandler():GetCounter(0x68)==3
end
-- 效果④计数筛选函数：检查卡片是否为当前攻击力0且种族为岩石族的怪兽
function s.ddfilter(c)
	return c:IsAttack(0) and c:IsRace(RACE_ROCK)
end
-- 效果④发动条件：获取自己墓地攻击力0的岩石族怪兽，检查不同卡名种类数是否达到3种以上
function s.ddcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己墓地中所有满足攻击力0且岩石族条件的怪兽组
	local g=Duel.GetMatchingGroup(s.ddfilter,tp,LOCATION_GRAVE,0,nil)
	return g:GetClassCount(Card.GetCode)>=3
end
-- 效果④的效果处理函数：注册一个持续至本回合结束的全局伤害变更效果，使对方受到的效果伤害变成2倍
function s.ddop(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合，对方受到的效果伤害变成2倍。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CHANGE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(0,1)
	e1:SetValue(s.damval)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将效果伤害翻倍效果注册为由发动方持有的全局效果（目标玩家设为对方）
	Duel.RegisterEffect(e1,tp)
end
-- 伤害变更数值计算函数：若伤害原因包含 REASON_EFFECT（效果伤害）则将数值乘以2，否则保持原值
function s.damval(e,re,val,r,rp,rc)
	if r&REASON_EFFECT==REASON_EFFECT then
		return val*2
	else return val end
end
