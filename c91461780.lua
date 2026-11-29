--神を超えたしもべ－青眼の究極竜
local s,id,o=GetID()
-- 定义超越神的仆从-青眼究极龙的初始化函数，设置苏生限制与3只「青眼白龙」的融合条件，并注册效果抗性、3次攻击及战斗阶段破坏效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 注册融合召唤条件：需以3只卡号89631139（「青眼白龙」）作为融合素材（允许使用融合素材替代怪兽）
	aux.AddFusionProcCodeRep(c,89631139,3,true,true)
	-- ①：场上的这张卡不会被效果破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	-- ②：对手回合中，场上的这张卡不受对手发动的效果影响。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_IMMUNE_EFFECT)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.eitcon)
	e2:SetValue(s.efilter)
	c:RegisterEffect(e2)
	-- ③：这张卡在同1次的战斗阶段中可以作3次攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_EXTRA_ATTACK)
	e3:SetValue(2)
	c:RegisterEffect(e3)
	-- ④：自己·对手的战斗阶段，以对手场上1只这个回合特殊召唤的怪兽或对手场上1张里侧表示的卡为对象才能发动（这个效果1回合可以使用最多3次，同一连锁上只能发动1次）。那张卡破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetHintTiming(0,TIMING_BATTLE_START+TIMING_BATTLE_END)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(3,id)
	e4:SetCondition(s.descon)
	e4:SetTarget(s.destg)
	e4:SetOperation(s.desop)
	c:RegisterEffect(e4)
end
-- 效果免疫e2的适用条件函数：判断当前是否为对手的回合
function s.eitcon(e)
	-- 判断当前回合玩家是否为效果控制者的对手
	return Duel.GetTurnPlayer()==1-e:GetHandlerPlayer()
end
-- 效果免疫e2的免疫过滤函数：筛选由对手玩家持有且属于发动的效果
function s.efilter(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer() and te:IsActivated()
end
-- 破坏效果e4的发动条件函数：判断当前是否处于战斗阶段
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前阶段是否为双方任一玩家的战斗阶段
	return Duel.IsBattlePhase()
end
-- 破坏对象过滤函数：筛选本回合特殊召唤的怪兽或里侧表示的卡
function s.desfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsStatus(STATUS_SPSUMMON_TURN) or c:IsFacedown()
end
-- 破坏效果e4的目标函数：检查本连锁尚未发动过此效果且对手场上存在符合条件的卡，记录连锁标记并选取1个对象及设置破坏信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsOnField() and s.desfilter(chkc) and chkc:IsControler(1-tp) end
	-- 发动前检查自身在本连锁中未注册过标记且对手场上存在可取对象的符合条件卡片
	if chk==0 then return c:GetFlagEffect(id)==0 and Duel.IsExistingTarget(s.desfilter,tp,0,LOCATION_ONFIELD,1,nil) end
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_CHAIN,0,1)
	-- 发送选择要破坏卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从对手场上选择1张满足条件的对象卡
	local g=Duel.SelectTarget(tp,s.desfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的操作信息：声明将破坏所选的对象卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 破坏效果e4的效果处理函数：若对象卡仍与连锁相关且在场上，则将其效果破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果发动时指定的第一个对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsOnField() then
		-- 以效果破坏目标卡片
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
