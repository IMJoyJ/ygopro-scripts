--クロノダイバー・ハック
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：只要这张卡在魔法与陷阱区域存在，自己场上的超量怪兽在特殊召唤的回合不会成为对方的效果的对象，不会被对方的效果破坏。
-- ②：以自己场上1只超量怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时上升那些超量素材数量×300。并且那只怪兽有原本持有者是对方的卡在作为超量素材的场合，更在这个回合让那只怪兽可以直接攻击。
function c81670445.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在魔法与陷阱区域存在，自己场上的超量怪兽在特殊召唤的回合不会被对方的效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(c81670445.xyztarget)
	e2:SetValue(c81670445.indesval)
	c:RegisterEffect(e2)
	-- ①：只要这张卡在魔法与陷阱区域存在，自己场上的超量怪兽在特殊召唤的回合不会成为对方的效果的对象。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(LOCATION_MZONE,0)
	e3:SetTarget(c81670445.xyztarget)
	-- 指定保护范围价值函数为aux.tgoval，仅阻止对方的效果以适用怪兽为对象（己方效果仍可正常取对象）。
	e3:SetValue(aux.tgoval)
	c:RegisterEffect(e3)
	-- 这个卡名的②的效果1回合只能使用1次。②：以自己场上1只超量怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时上升那些超量素材数量×300。并且那只怪兽有原本持有者是对方的卡在作为超量素材的场合，更在这个回合让那只怪兽可以直接攻击。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(81670445,0))
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_SZONE)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetCountLimit(1,81670445)
	e4:SetTarget(c81670445.atktg)
	e4:SetOperation(c81670445.atkop)
	c:RegisterEffect(e4)
end
-- 定义EFFECT_INDESTRUCTABLE_EFFECT的Value回调函数：判断造成破坏效果的玩家rp是否为对方。
function c81670445.indesval(e,re,rp)
	-- 【防御性警告/YGO104】常规双方效果破坏流程中ocgcore会将reason_player设为0或1（含EFFECT_SELF_DESTROY与SetUniqueOnField在operations.cpp(1231,1250)中也会设为控制者/效果操作者），但card.h(62)/field.h(44)中reason_player默认值为PLAYER_NONE(2)，且libduel.cpp(213-214)允许Duel.Destroy第4参数显式传入自定义reason_player；使用rp~=e:GetHandlerPlayer()在rp为PLAYER_NONE等非玩家值时也会返回true而误判为对方效果。建议按现代规范改为return rp==1-e:GetHandlerPlayer()。
	return rp~=e:GetHandlerPlayer()
end
-- 定义①效果的适用对象过滤函数：检查怪兽是否为超量怪兽且处于本回合特殊召唤的状态（STATUS_SPSUMMON_TURN）。
function c81670445.xyztarget(e,c)
	return c:IsType(TYPE_XYZ) and c:IsStatus(STATUS_SPSUMMON_TURN)
end
-- 定义②效果的目标怪兽过滤函数：表侧表示、超量怪兽且至少拥有1个超量素材。
function c81670445.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:GetOverlayCount()>0
end
-- 定义②效果的取对象函数：校验并让玩家选择自己怪兽区1只拥有超量素材的表侧超量怪兽作为对象。
function c81670445.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c81670445.filter(chkc) end
	-- 发动前校验：自己怪兽区是否存在至少1只表侧表示且带有超量素材的超量怪兽。
	if chk==0 then return Duel.IsExistingTarget(c81670445.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己发送选择提示：请选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家选择自己怪兽区1只带超量素材的表侧超量怪兽作为效果对象。
	Duel.SelectTarget(tp,c81670445.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 定义超量素材归属判定函数：检查某张超量素材的原本持有者（owner）是否不是当前效果控制者（即原持有者为对方）。
function c81670445.matfil(c,e)
	return c:GetOwner()~=e:GetHandlerPlayer()
end
-- 定义②效果的处理函数：确认永续魔法与对象怪兽仍有效后，赋予对象怪兽攻击力上升效果，若含有原持有者是对方的超量素材再赋予本回合直接攻击能力。
function c81670445.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的目标超量怪兽。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 那只怪兽的攻击力直到回合结束时上升那些超量素材数量×300。（注：此效果由魔陷c施加于怪兽tc，owner~=handler，不适用FAQ 18191的RESET_DISABLE规则。）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(tc:GetOverlayCount()*300)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		if tc:GetOverlayGroup():IsExists(c81670445.matfil,1,nil,e) then
			-- 并且那只怪兽有原本持有者是对方的卡在作为超量素材的场合，更在这个回合让那只怪兽可以直接攻击。
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DIRECT_ATTACK)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e2)
		end
	end
end
