--ダラダラサウルス
local s,id,o=GetID()
-- 初始化卡片效果，设置同调召唤手续、苏生限制，并注册①～④的效果。
function s.initial_effect(c)
	-- 设置同调召唤手续：需以场上守备表示的调整与1只以上场上守备表示的调整以外的怪兽作为同调素材。
	aux.AddSynchroProcedure(c,s.matfilter,aux.NonTuner(s.matfilter),1)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤的场合，若这张卡为攻击表示则强制发动。这张卡变成表侧守备表示。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.poscon)
	e1:SetTarget(s.postg)
	e1:SetOperation(s.posop)
	c:RegisterEffect(e1)
	-- ②：只要守备表示的这张卡在怪兽区域存在，场上的表侧表示怪兽变成表侧守备表示。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SET_POSITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetCondition(s.poscon2)
	e2:SetTarget(s.postg2)
	e2:SetValue(POS_FACEUP_DEFENSE)
	c:RegisterEffect(e2)
	-- ③：只要守备表示的这张卡在怪兽区域存在，任一方发动卡的效果时，该玩家不能连锁那个效果的发动再把卡的效果发动。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.poscon2)
	e3:SetOperation(s.chainop)
	c:RegisterEffect(e3)
	-- ④：双方结束阶段，若这张卡为守备表示则强制发动。双方玩家各自回复自身场上守备表示怪兽数量×500的基本分。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_RECOVER)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetRange(LOCATION_MZONE)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetCountLimit(1)
	e4:SetCondition(s.poscon2)
	e4:SetTarget(s.rectg)
	e4:SetOperation(s.recop)
	c:RegisterEffect(e4)
end
-- 过滤条件：场上处于守备表示的怪兽。
function s.matfilter(c)
	return c:IsOnField() and c:IsPosition(POS_DEFENSE)
end
-- 定义①效果的发动条件函数：判断这张卡是否处于攻击表示。
function s.poscon(e)
	return e:GetHandler():IsAttackPos()
end
-- 定义①效果的目标设定函数，声明将改变这张卡的表示形式。
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息，声明①效果将改变这张卡的表示形式。
	Duel.SetOperationInfo(0,CATEGORY_POSITION,e:GetHandler(),1,0,0)
end
-- 定义①效果的处理函数：若这张卡仍表侧攻击表示且与连锁有联系，将其变为表侧守备表示。
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsAttackPos() and c:IsRelateToChain() then
		-- 将这张卡的表示形式变更为表侧守备表示。
		Duel.ChangePosition(c,POS_FACEUP_DEFENSE)
	end
end
-- 定义②③④效果通用的适用及发动条件函数：检查这张卡是否处于守备表示。
function s.poscon2(e)
	return e:GetHandler():IsDefensePos()
end
-- 定义②效果的作用对象过滤函数：影响场上所有表侧表示的怪兽。
function s.postg2(e,c)
	return c:IsFaceup()
end
-- 定义③效果的连续处理函数：在每次有效果进入连锁时限制同一玩家继续连锁。
function s.chainop(e,tp,eg,ep,ev,re,r,rp)
	-- 设置连锁限制，禁止发动当前效果的玩家自身连锁发动。
	Duel.SetChainLimit(s.chainlm(ep))
end
-- 生成连锁限制判定闭包：仅当试图连锁的玩家不同于原效果发动者时才允许连锁。
function s.chainlm(p)
	return function(e,rp,tp)
		return tp~=p
	end
end
-- 定义④效果的目标设定函数，计算双方当前的回复量并设置操作信息。
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 计算自己场上守备表示怪兽数量对应的基本分回复量（每只500）。
	local rec1=Duel.GetMatchingGroupCount(Card.IsDefensePos,tp,LOCATION_MZONE,0,nil)*500
	-- 计算对方场上守备表示怪兽数量对应的基本分回复量（每只500）。
	local rec2=Duel.GetMatchingGroupCount(Card.IsDefensePos,tp,0,LOCATION_MZONE,nil)*500
	-- 设置操作信息，声明双方玩家将合计回复相应数值的基本分。
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,PLAYER_ALL,rec1+rec2)
end
-- 定义④效果的处理函数：根据双方场上守备表示怪兽数量各自回复基本分并完成数值变化结算。
function s.recop(e,tp,eg,ep,ev,re,r,rp)
	-- 计算自己场上守备表示怪兽数量对应的基本分回复量（每只500）。
	local rec1=Duel.GetMatchingGroupCount(Card.IsDefensePos,tp,LOCATION_MZONE,0,nil)*500
	-- 计算对方场上守备表示怪兽数量对应的基本分回复量（每只500）。
	local rec2=Duel.GetMatchingGroupCount(Card.IsDefensePos,tp,0,LOCATION_MZONE,nil)*500
	-- 以效果使自己回复计算所得的基本分（分段结算）。
	Duel.Recover(tp,rec1,REASON_EFFECT,true)
	-- 以效果使对方回复计算所得的基本分（分段结算）。
	Duel.Recover(1-tp,rec2,REASON_EFFECT,true)
	-- 完成分段基本分回复结算并触发对应时点。
	Duel.RDComplete()
end
