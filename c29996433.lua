--ダイナレスラー・カポエラプトル
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：攻击表示的这张卡不会被战斗破坏，被对方怪兽攻击的伤害步骤结束时这张卡变成守备表示。
-- ②：这张卡在怪兽区域守备表示存在的场合，自己·对方的准备阶段才能发动。从卡组把1只「恐龙摔跤手·卡波耶拉盗龙」特殊召唤。
function c29996433.initial_effect(c)
	-- ①：攻击表示的这张卡不会被战斗破坏，
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetValue(1)
	e1:SetCondition(c29996433.indcon)
	c:RegisterEffect(e1)
	-- 被对方怪兽攻击的伤害步骤结束时这张卡变成守备表示。
	local e2=Effect.CreateEffect(c)
	-- 【静态诊断 YGO402 / Info（冗余配置，非实战Bug）】e2 为不入连锁的 EFFECT_TYPE_CONTINUOUS 效果，SetCategory(CATEGORY_POSITION) 仅对入连锁效果的分类检测生效，此处设置无实际作用，属于旧脚本冗余写法，可删除。
	e2:SetCategory(CATEGORY_POSITION)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_DAMAGE_STEP_END)
	e2:SetCondition(c29996433.poscon)
	e2:SetOperation(c29996433.posop)
	c:RegisterEffect(e2)
	-- ②：这张卡在怪兽区域守备表示存在的场合，自己·对方的准备阶段才能发动。从卡组把1只「恐龙摔跤手·卡波耶拉盗龙」特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(29996433,0))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,29996433)
	e3:SetCondition(c29996433.spcon)
	e3:SetTarget(c29996433.sptg)
	e3:SetOperation(c29996433.spop)
	c:RegisterEffect(e3)
end
-- 定义①效果的适用条件函数：仅当这张卡处于攻击表示时，不会被战斗破坏的永续效果生效。
function c29996433.indcon(e)
	return e:GetHandler():IsAttackPos()
end
-- 定义①效果变守备表示的触发条件函数：判断这张卡是否是本次战斗的攻击对象且仍与本次战斗保持关联。
function c29996433.poscon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查这张卡是否为被攻击目标（Duel.GetAttackTarget()）且未在战斗途中离场或重置（IsRelateToBattle()）。
	return e:GetHandler()==Duel.GetAttackTarget() and e:GetHandler():IsRelateToBattle()
end
-- 定义①效果变守备表示的处理函数：如果这张卡仍处于攻击表示，则将其变为表侧守备表示。
function c29996433.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsAttackPos() then
		-- 将这张卡的表示形式变更为表侧守备表示（POS_FACEUP_DEFENSE）。
		Duel.ChangePosition(c,POS_FACEUP_DEFENSE)
	end
end
-- 定义②效果的发动条件函数：仅当这张卡在怪兽区域处于守备表示时满足条件。
function c29996433.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsDefensePos()
end
-- 定义②效果的特殊召唤过滤函数：筛选卡名为「恐龙摔跤手·卡波耶拉盗龙」（29996433）且可以被效果e正常特殊召唤的怪兽。
function c29996433.spfilter(c,e,tp)
	return c:IsCode(29996433) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义②效果的发动处理（Target）函数：检测自己怪兽区域是否有空位且卡组中存在可特殊召唤的同名怪兽，并登记特殊召唤操作信息。
function c29996433.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在发动前检查（chk==0）时，先确认自己场上至少有1个可用的怪兽区域空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并确认自己卡组中至少存在1只符合条件的「恐龙摔跤手·卡波耶拉盗龙」可供特殊召唤。
		and Duel.IsExistingMatchingCard(c29996433.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记当前连锁的操作信息：将要从自己卡组特殊召唤1只不确定的怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 定义②效果的效果处理（Operation）函数：再次检查空位后，提示玩家从卡组选择1只同名怪兽并特殊召唤到自己场上。
function c29996433.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次确认自己怪兽区域仍有空位；若无空位则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向发动玩家发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己卡组中选择1只满足特殊召唤条件的「恐龙摔跤手·卡波耶拉盗龙」。
	local g=Duel.SelectMatchingCard(tp,c29996433.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 如果成功选到怪兽，则将其以表侧表示（攻击或守备表示）特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
