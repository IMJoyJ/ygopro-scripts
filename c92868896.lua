--ドラグニティ－セナート
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：从手卡丢弃1张「龙骑兵团」卡才能发动。从卡组选1只「龙骑兵团」调整当作装备卡使用给这张卡装备。这个效果的发动后，直到回合结束时自己不是龙族怪兽不能从额外卡组特殊召唤。
-- ②：自己场上的「龙骑兵团」卡被战斗·效果破坏的场合，可以作为代替把给这张卡装备的1张「龙骑兵团」卡破坏。
function c92868896.initial_effect(c)
	-- ①：从手卡丢弃1张「龙骑兵团」卡才能发动。从卡组选1只「龙骑兵团」调整当作装备卡使用给这张卡装备。这个效果的发动后，直到回合结束时自己不是龙族怪兽不能从额外卡组特殊召唤。（包含「这个卡名的①的效果1回合只能使用1次」的同名卡限制）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(92868896,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,92868896)
	e1:SetCost(c92868896.eqcost)
	e1:SetTarget(c92868896.eqtg)
	e1:SetOperation(c92868896.eqop)
	c:RegisterEffect(e1)
	-- ②：自己场上的「龙骑兵团」卡被战斗·效果破坏的场合，可以作为代替把给这张卡装备的1张「龙骑兵团」卡破坏。（缺陷提示：第17行误将本效果的SetDescription写在了已注册的e1上，应改为e2:SetDescription(aux.Stringid(92868896,1))）
	local e2=Effect.CreateEffect(c)
	-- 【脚本缺陷/YGO324】此处变量名复制粘贴遗漏，e1已在第15行完成注册，此处误调用e1:SetDescription(aux.Stringid(92868896,1))而非正在配置的e2；实际影响：覆盖了①效果e1的描述为索引1，并导致②效果e2缺少预期描述；正确写法：改为e2:SetDescription(aux.Stringid(92868896,1))
	e1:SetDescription(aux.Stringid(92868896,1))
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(c92868896.reptg)
	e2:SetValue(c92868896.repval)
	e2:SetOperation(c92868896.repop)
	c:RegisterEffect(e2)
end
-- 过滤器：检查卡片是否是「龙骑兵团」卡且可以丢弃
function c92868896.cfilter(c)
	return c:IsSetCard(0x29) and c:IsDiscardable()
end
-- ①效果的发动代价：从手卡丢弃1张「龙骑兵团」卡（不包含这张卡本身）
function c92868896.eqcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查手卡中除这张卡自身外是否存在至少1张可丢弃的「龙骑兵团」卡
	if chk==0 then return Duel.IsExistingMatchingCard(c92868896.cfilter,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 让玩家从手卡选择除这张卡自身外的1张「龙骑兵团」卡作为代价丢弃
	Duel.DiscardHand(tp,c92868896.cfilter,1,1,REASON_COST+REASON_DISCARD,e:GetHandler())
end
-- 过滤器：检查卡片是否是「龙骑兵团」调整且未被禁止（可当作装备卡使用）
function c92868896.eqfilter(c,ec)
	return c:IsSetCard(0x29) and c:IsType(TYPE_TUNER) and not c:IsForbidden()
end
-- ①效果的目标检查：发动前确认己方魔法与陷阱区域有空位且卡组存在满足条件的「龙骑兵团」调整
function c92868896.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方魔法与陷阱区域是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查己方卡组是否存在至少1只满足条件的「龙骑兵团」调整
		and Duel.IsExistingMatchingCard(c92868896.eqfilter,tp,LOCATION_DECK,0,1,nil,e:GetHandler()) end
end
-- ①效果的处理：若满足条件则从卡组选1只「龙骑兵团」调整装备给这张卡并设置装备限制，随后适用龙族额外卡组特殊召唤限制
function c92868896.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查己方魔法与陷阱区域仍有空位，且这张卡表侧表示存在并与该效果保持联系
	if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 向控制者显示提示信息“请选择要装备的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 让玩家从卡组选择1只满足条件的「龙骑兵团」调整
		local g=Duel.SelectMatchingCard(tp,c92868896.eqfilter,tp,LOCATION_DECK,0,1,1,nil,c)
		if g:GetCount()>0 then
			-- 将选中的「龙骑兵团」调整当作装备卡使用给这张卡装备
			Duel.Equip(tp,g:GetFirst(),c)
			-- 为装备的调整赋予装备对象限制效果，使其只能装备给这张卡（从卡组选1只「龙骑兵团」调整当作装备卡使用给这张卡装备）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(c92868896.eqlimit)
			e1:SetLabelObject(c)
			g:GetFirst():RegisterEffect(e1)
		end
	end
	-- 这个效果的发动后，直到回合结束时自己不是龙族怪兽不能从额外卡组特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	e2:SetTarget(c92868896.splimit)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 向玩家注册持续到回合结束时的自肃效果（限制额外卡组特殊召唤）
	Duel.RegisterEffect(e2,tp)
end
-- 装备限制判定函数：仅允许装备给e:GetLabelObject()所记录的这张卡自身
function c92868896.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- 特殊召唤限制条件：禁止从额外卡组特殊召唤非龙族的怪兽
function c92868896.splimit(e,c)
	return not c:IsRace(RACE_DRAGON) and c:IsLocation(LOCATION_EXTRA)
end
-- 代破对象过滤器：检查是否是己方场上表侧表示的「龙骑兵团」卡，且正因战斗或效果将被破坏、尚未被代替破坏
function c92868896.repfilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsOnField() and c:IsSetCard(0x29)
		and (c:IsReason(REASON_BATTLE) or c:IsReason(REASON_EFFECT)) and not c:IsReason(REASON_REPLACE)
end
-- 代替破坏消耗品过滤器：检查是否是给这张卡装备的魔法与陷阱区域的「龙骑兵团」卡，且可被破坏、尚未被确认破坏
function c92868896.desfilter(c,e)
	return c:IsLocation(LOCATION_SZONE) and c:IsSetCard(0x29)
		and e:GetHandler():GetEquipGroup():IsContains(c)
		and c:IsDestructable(e) and not c:IsStatus(STATUS_DESTROY_CONFIRMED)
end
-- ②效果的代替破坏判定：检查被破坏卡组中是否有符合条件的己方「龙骑兵团」卡，以及是否有可代替破坏的装备卡，并询问是否适用
function c92868896.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return eg:IsExists(c92868896.repfilter,1,nil,tp)
		-- 检查双方魔法与陷阱区域是否存在至少1张满足条件的、由这张卡装备的「龙骑兵团」卡
		and Duel.IsExistingMatchingCard(c92868896.desfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,nil,e) end
	-- 向控制者弹出是否适用「龙骑兵团-元老院」代替破坏效果的选择提示
	if Duel.SelectEffectYesNo(tp,e:GetHandler(),96) then
		-- 向控制者显示提示信息“请选择要代替破坏的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE)  --"请选择要代替破坏的卡"
		-- 让玩家从这张卡装备的「龙骑兵团」卡中选择1张作为代替破坏的卡
		local g=Duel.SelectMatchingCard(tp,c92868896.desfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,1,nil,e)
		e:SetLabelObject(g:GetFirst())
		g:GetFirst():SetStatus(STATUS_DESTROY_CONFIRMED,true)
		return true
	end
	return false
end
-- 代替破坏适用值判定函数：确认某张卡是否满足己方场上「龙骑兵团」卡的代破保护条件
function c92868896.repval(e,c)
	return c92868896.repfilter(c,e:GetHandlerPlayer())
end
-- ②效果的处理：取消选定装备卡的确认破坏状态并将其作为代替破坏
function c92868896.repop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	tc:SetStatus(STATUS_DESTROY_CONFIRMED,false)
	-- 将选中的装备卡作为效果的代替破坏送去墓地
	Duel.Destroy(tc,REASON_EFFECT+REASON_REPLACE)
end
