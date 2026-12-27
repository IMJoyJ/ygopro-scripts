--エーリアン・スカル
-- 效果：
-- 可以把对方场上1只3星以下的怪兽解放，这张卡从手卡往对方场上特殊召唤。这个方法特殊召唤的场合，这个回合自己不能通常召唤，特殊召唤时给这张卡放置1个A指示物。只要这张卡在场上表侧表示存在，有A指示物放置的怪兽和名字带有「外星」的怪兽进行战斗的场合，只在伤害计算时A指示物每有1个攻击力·守备力下降300。
function c25920413.initial_effect(c)
	-- 可以把对方场上1只3星以下的怪兽解放，这张卡从手卡往对方场上特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SPSUM_PARAM)
	e1:SetRange(LOCATION_HAND)
	e1:SetTargetRange(POS_FACEUP,1)
	e1:SetCondition(c25920413.spcon)
	e1:SetTarget(c25920413.sptg)
	e1:SetOperation(c25920413.spop)
	e1:SetValue(SUMMON_VALUE_SELF)
	c:RegisterEffect(e1)
	-- 特殊召唤时给这张卡放置1个A指示物。（此为不入连锁的连续效果，第18行SetCategory为冗余标注）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(25920413,0))  --"放置「A指示物」"
	-- Info级冗余提示[YGO402]：e2为不入连锁的EFFECT_TYPE_CONTINUOUS效果，SetCategory仅用于入连锁效果的发动前分类判定，此处写SetCategory(CATEGORY_COUNTER)无实际作用但也无规则副作用，可省略
	e2:SetCategory(CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(c25920413.ctcon)
	e2:SetOperation(c25920413.ctop)
	c:RegisterEffect(e2)
	-- 只要这张卡在场上表侧表示存在，有A指示物放置的怪兽和名字带有「外星」的怪兽进行战斗的场合，只在伤害计算时A指示物每有1个攻击力·守备力下降300。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e3:SetCondition(c25920413.adcon)
	e3:SetTarget(c25920413.adtg)
	e3:SetValue(c25920413.adval)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e4)
end
c25920413.counter_add_list={0x100e}
c25920413.mentioned_counter={
	[0x100e]=true,
}
-- 定义特殊召唤解放目标的过滤函数：对方场上3星以下、表侧表示、可解放且解放后对方场上仍有空位
function c25920413.spfilter(c,tp)
	return c:IsLevelBelow(3) and c:IsFaceup() and c:IsReleasable(REASON_SPSUMMON)
		-- 检查解放卡片c后对方场上是否仍有可用于特殊召唤本卡的怪兽区空位
		and Duel.GetMZoneCount(1-tp,c,tp)
end
-- 定义特殊召唤手续的发动条件函数
function c25920413.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己本回合是否尚未进行通常召唤或盖放
	return Duel.GetActivityCount(tp,ACTIVITY_NORMALSUMMON)==0
		-- 检查对方场上是否存在至少1只满足条件的3星以下怪兽可供解放
		and Duel.IsExistingMatchingCard(c25920413.spfilter,tp,0,LOCATION_MZONE,1,nil,tp)
end
-- 定义特殊召唤手续的选择目标函数：让玩家选择要解放的对方怪兽（支持取消）
function c25920413.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取对方场上所有符合解放条件的怪兽组
	local g=Duel.GetMatchingGroup(c25920413.spfilter,tp,0,LOCATION_MZONE,nil,tp)
	-- 提示玩家选择要解放的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 定义特殊召唤手续的处理函数：解放目标怪兽并施加本回合禁止通常召唤·盖放的誓约
function c25920413.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤规则解放选中的对方怪兽
	Duel.Release(g,REASON_SPSUMMON)
	-- 这个方法特殊召唤的场合，这个回合自己不能通常召唤
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	-- 为自己注册本回合不能通常召唤的效果
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_MSET)
	-- 为自己注册本回合不能通常盖放怪兽的效果
	Duel.RegisterEffect(e2,tp)
end
-- 定义放置A指示物的条件函数：确认这张卡是通过自身规则特殊召唤出场
function c25920413.ctcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF
end
-- 定义放置A指示物的处理函数：若表侧表示则给自己放置1个A指示物
function c25920413.ctop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() then
		c:AddCounter(0x100e,1)
	end
end
-- 定义攻守下降效果的生效条件函数：仅在伤害计算时且存在攻击目标怪兽时适用
function c25920413.adcon(e)
	-- 检查当前阶段是否为伤害计算时且不是直接攻击
	return Duel.GetCurrentPhase()==PHASE_DAMAGE_CAL and Duel.GetAttackTarget()
end
-- 定义攻守下降效果的作用对象函数：自身带有A指示物且战斗对手是「外星」怪兽的卡片
function c25920413.adtg(e,c)
	local bc=c:GetBattleTarget()
	return bc and c:GetCounter(0x100e)~=0 and bc:IsSetCard(0xc)
end
-- 定义攻守下降数值函数：每有1个A指示物攻击力·守备力下降300
function c25920413.adval(e,c)
	return c:GetCounter(0x100e)*-300
end
