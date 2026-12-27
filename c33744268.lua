--Z－ジリオン・キャタピラー
-- 效果：
-- ①：这张卡特殊召唤的场合才能发动。自己的除外状态的1只机械族·光属性·4星怪兽当作装备魔法卡使用给这张卡装备。这个回合，自己不是光属性怪兽不能从额外卡组特殊召唤。
-- ②：1回合1次，可以把1个以下效果发动。
-- ●以自己场上1只机械族怪兽为对象，把这张卡当作装备魔法卡使用来装备。装备怪兽被战斗·效果破坏的场合，作为代替把这张卡破坏。
-- ●装备状态的这张卡特殊召唤。
local s,id,o=GetID()
-- 注册卡片的同盟通用属性与效果，以及①的特殊召唤成功时装备除外状态机械族·光属性·4星怪兽的效果。
function s.initial_effect(c)
	-- 调用辅助函数为本卡注册同盟怪兽的共有基本效果（②：以自己场上机械族怪兽为对象装备/代破、装备状态特殊召唤等）。
	aux.EnableUnionAttribute(c,s.filter)
	-- ①：这张卡特殊召唤的场合才能发动。自己的除外状态的1只机械族·光属性·4星怪兽当作装备魔法卡使用给这张卡装备。这个回合，自己不是光属性怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"装备效果"
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)
end
-- 定义同盟装备对象的过滤函数，仅允许机械族怪兽作为本卡的装备对象。
function s.filter(c)
	return c:IsRace(RACE_MACHINE)
end
-- 定义①效果的被装备怪兽过滤函数，筛选表侧存在（IsFaceupEx）、机械族、光属性、4星、满足场上唯一性检查且未处于禁止状态的怪兽。
function s.eqfilter(c,tc,tp)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsLevel(4) and c:IsFaceupEx()
		and c:CheckUniqueOnField(tp) and not c:IsForbidden()
end
-- ①效果（e1）的目标函数，发动前检查除外区是否存在可装备怪兽及魔陷区是否有空位，并声明装备操作信息。（【脚本缺陷/YGO301】e1为非取对象效果，但chk==0误用了Duel.IsExistingTarget，应改用Duel.IsExistingMatchingCard。）
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 【真实脚本缺陷/YGO301】e1未设置EFFECT_FLAG_CARD_TARGET且结算函数s.eqop调用的是Duel.SelectMatchingCard（非取对象效果），但此处发动条件检查却误用了Duel.IsExistingTarget。这会错误地额外应用取对象合法性过滤（如排除具有取对象抗性的卡，导致原本合法时无法发动）；正确写法应改用Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_REMOVED,0,1,nil,c,tp)。
	if chk==0 then return Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_REMOVED,0,1,nil,c,tp)
		-- 并且确认自己魔法与陷阱区至少有1个可用空位。
		and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
	-- 向当前玩家发送选择提示「请选择表侧表示的卡」（注：s.eqtg内并未执行选卡，实际选卡提示在s.eqop中再次发送）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 设置操作信息，声明本效果将从自己除外区选择1张卡进行装备。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,nil,1,tp,LOCATION_REMOVED)
end
-- ①效果（e1）的处理函数：若自身仍表侧在场、与效果有联系且魔陷区有空位，则从自己除外区选1只符合条件的怪兽当作装备卡装备给自身并绑定装备限制；无论是否成功装备，都会施加本回合只能从额外卡组特殊召唤光属性怪兽的自肃。
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判断此卡是否仍与本效果有联系、处于表侧表示，且自己魔陷区仍有空位。
	if c:IsRelateToEffect(e) and c:IsFaceup() and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 向当前玩家发送选择提示，界面显示「请选择要装备的卡」。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 让玩家从自己除外区选择1张满足s.eqfilter条件的怪兽。
		local g=Duel.SelectMatchingCard(tp,s.eqfilter,tp,LOCATION_REMOVED,0,1,1,nil,c,tp)
		local sc=g:GetFirst()
		-- 若成功选中卡片且将其作为装备卡装备给此卡成功，则进入后续装备限制注册流程。
		if sc and Duel.Equip(tp,sc,c) then
			-- 当作装备魔法卡使用给这张卡装备。（为被装备怪兽注册EFFECT_EQUIP_LIMIT，限定仅能装备给本卡且不会被无效、标准重置。）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetLabelObject(c)
			e1:SetValue(s.eqlimit)
			sc:RegisterEffect(e1)
		end
	end
	-- 这个回合，自己不是光属性怪兽不能从额外卡组特殊召唤。（注册玩家场地限制效果直到回合结束。）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将上述不能从额外卡组特殊召唤非光属性怪兽的限制效果注册到当前玩家tp上。
	Duel.RegisterEffect(e1,tp)
end
-- 定义特殊召唤限制的过滤函数，返回true表示禁止从额外卡组特殊召唤非光属性怪兽。
function s.splimit(e,c)
	return not c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsLocation(LOCATION_EXTRA)
end
-- 定义装备限制的判定函数，仅当待检测的装备目标等于此前保存的本卡（LabelObject）时返回true。
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end
