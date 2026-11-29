--ゴーストリック・リッチー
local s,id,o=GetID()
-- 初始化卡片效果：注册通常召唤限制、召唤或反转时盖放「鬼计」魔陷并赋予当回合发动权、以及自己主要阶段1回合1次变为里侧守备表示的效果。
function s.initial_effect(c)
	-- 自己场上没有表侧表示「鬼计」怪兽存在的场合，这张卡不能表侧表示召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_SUMMON)
	e1:SetCondition(s.sumcon)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡召唤·反转的场合发动。从卡组把1张「鬼计」速攻魔法卡或通常陷阱卡在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_FLIP)
	c:RegisterEffect(e3)
	-- ②：自己主要阶段才能发动（1回合只能使用1次）。这张卡变成里侧守备表示。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTarget(s.postg)
	e4:SetOperation(s.posop)
	c:RegisterEffect(e4)
end
-- 过滤条件：判断是否为表侧表示的「鬼计」怪兽。
function s.sfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x8d)
end
-- 通常召唤限制条件函数：检查自己怪兽区是否不存在表侧表示的「鬼计」怪兽。
function s.sumcon(e)
	-- 判断自己怪兽区是否不存在表侧表示的「鬼计」怪兽。
	return not Duel.IsExistingMatchingCard(s.sfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
-- 过滤条件：判断是否为可盖放的「鬼计」速攻魔法卡或通常陷阱卡。
function s.setfilter(c)
	return c:IsSetCard(0x8d) and c:IsSSetable()
		and (c:IsType(TYPE_QUICKPLAY) or c:GetType()==TYPE_TRAP)
end
-- 召唤·反转诱发效果的目标设定函数，必发效果直接返回true。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
-- 召唤·反转诱发效果的处理函数：若魔陷区有空位则从卡组盖放1张「鬼计」速攻魔法或通常陷阱并允许其在盖放回合发动，随后对自身施加本回合只能特召暗属性怪兽的限制。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己的魔法与陷阱区域是否还有空余格子。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 向自己发送提示信息，要求选择要盖放的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
		-- 让玩家从卡组选择1张「鬼计」速攻魔法卡或通常陷阱卡。
		local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
		local tc=g:GetFirst()
		-- 确认选中卡片并将该卡盖放到自己的魔法与陷阱区域。
		if tc and Duel.SSet(tp,tc)~=0 then
			-- 这个效果盖放的卡在盖放的回合也能发动。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetDescription(aux.Stringid(id,2))
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
			if tc:IsType(TYPE_QUICKPLAY) then
				e1:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
			else
				e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
			end
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
	-- 这个效果发动后，直到回合结束时自己不是暗属性怪兽不能特殊召唤。
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	e2:SetTarget(s.splimit)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己注册持续至回合结束时的暗属性以外特殊召唤限制效果。
	Duel.RegisterEffect(e2,tp)
end
-- 特殊召唤限制过滤函数：禁止特殊召唤暗属性以外的怪兽。
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsAttribute(ATTRIBUTE_DARK)
end
-- 变为里侧守备表示效果的目标设定函数：确认自身可变为里侧且本回合未在当前表侧状态使用过该效果，登记标记与操作信息。
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanTurnSet() and c:GetFlagEffect(id)==0 end
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_PHASE+PHASE_END,0,1)
	-- 向引擎登记连锁操作信息：改变自身1只怪兽的表示形式。
	Duel.SetOperationInfo(0,CATEGORY_POSITION,c,1,0,0)
end
-- 变为里侧守备表示效果的处理函数：确认自身仍与连锁相关且为表侧表示后，将其变为里侧守备表示。
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() and c:IsFaceup() then
		-- 将效果处理卡（自身）的表示形式变为里侧守备表示。
		Duel.ChangePosition(c,POS_FACEDOWN_DEFENSE)
	end
end
