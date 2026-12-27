--闘気炎斬龍
-- 效果：
-- 龙族怪兽＋战士族·炎属性怪兽
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：自己·对方回合，以自己场上1只战士族融合怪兽为对象才能发动。从自己的场上·墓地把这张卡当作装备魔法卡使用给那只自己怪兽装备。
-- ②：只要这张卡给「炎之剑士」或者有那个卡名记述的怪兽装备中，装备怪兽的攻击力上升700，同1次的战斗阶段中可以作2次攻击。
local s,id,o=GetID()
-- 初始化「斗气炎斩龙」的卡名记述、融合召唤手续及①②效果
function s.initial_effect(c)
	-- 记录本卡效果文本中记述了「炎之剑士」（45231177）卡名
	aux.AddCodeList(c,45231177)
	c:EnableReviveLimit()
	-- 添加融合召唤手续：龙族怪兽＋战士族·炎属性怪兽
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsRace,RACE_DRAGON),s.ffilter,true)
	-- ①：自己·对方回合，以自己场上1只战士族融合怪兽为对象才能发动。从自己的场上·墓地把这张卡当作装备魔法卡使用给那只自己怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE+LOCATION_GRAVE)
	e1:SetCountLimit(1,id)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)
	-- ②：只要这张卡给「炎之剑士」或者有那个卡名记述的怪兽装备中，装备怪兽的攻击力上升700，
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetCondition(s.eqcon)
	e2:SetValue(700)
	c:RegisterEffect(e2)
	-- ②：同1次的战斗阶段中可以作2次攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_EXTRA_ATTACK)
	e3:SetCondition(s.eqcon)
	e3:SetValue(1)
	c:RegisterEffect(e3)
end
-- 融合素材过滤函数：战士族且融合属性为炎属性的怪兽
function s.ffilter(c)
	return c:IsRace(RACE_WARRIOR) and c:IsFusionAttribute(ATTRIBUTE_FIRE)
end
-- ①效果的对象过滤条件：表侧表示的战士族融合怪兽
function s.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_WARRIOR) and c:IsType(TYPE_FUSION)
end
-- ①效果的target函数：检查魔陷区空位、唯一性及合法的己方战士族融合怪兽对象并选择之
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	-- [真缺陷/YGO304] 对象转移校验缺少自身排除 chkc~=c，与下方 Duel.IsExistingTarget/SelectTarget 排除本卡自身 c 不一致；若本卡在怪兽区域且满足 s.filter（如经种族变更变为战士族），「暗迁士」等转对象效果可能非法将对象转移至本卡自身（应补上 chkc~=c）
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.filter(chkc) end
	-- 发动检测：己方魔法与陷阱区域是否有可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and c:CheckUniqueOnField(tp)
		-- 检查己方怪兽区域除本卡外是否存在至少1只满足条件的表侧表示战士族融合怪兽
		and Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,c) end
	-- 向自己玩家发送提示：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从己方怪兽区域选择1只除本卡外的战士族融合怪兽作为装备对象
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,c)
	if c:IsLocation(LOCATION_GRAVE) then
		-- 若本卡发动时位于墓地，则登记涉及墓地离开的操作信息（用于「王家长眠之谷」等检测）
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,c,1,0,0)
	end
end
-- ①效果的operation函数：若本卡仍有效且满足装备条件则当作装备魔法卡装备给目标怪兽，否则将其送去墓地
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 获取发动时指定的目标怪兽
	local tc=Duel.GetFirstTarget()
	-- 若魔陷区无空位、目标转移至对方控制、变为里侧表示、不再与本效果相关或本卡无法在场上存在，则进入送墓分支
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) or not c:CheckUniqueOnField(tp) then
		-- 无法完成装备时，以效果原因将本卡送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 尝试将本卡当作装备卡装备给目标怪兽，若失败则结束处理
	if not Duel.Equip(tp,c,tc) then return end
	-- 为装备后的本卡注册不会被无效的装备对象限制（仅可装备给该目标怪兽）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(s.eqlimit)
	e1:SetLabelObject(tc)
	c:RegisterEffect(e1)
end
-- 装备限制校验函数：只允许装备给先前记录在 LabelObject 中的目标怪兽
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- ②效果的适用条件：装备怪兽是否为「炎之剑士」或记述有「炎之剑士」卡名的怪兽
function s.eqcon(e,tp,eg,ep,ev,re,r,rp)
	local qc=e:GetHandler():GetEquipTarget()
	-- 判断装备怪兽本身是否为「炎之剑士」（45231177）或效果文本记述有其卡名
	return (qc:IsCode(45231177) or aux.IsCodeListed(qc,45231177))
end
