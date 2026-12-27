--ヘビーメタルフォーゼ・アマルガム
-- 效果：
-- 「炼装」怪兽2只
-- 这个卡名的效果1回合只能使用1次。
-- ①：这张卡被效果从怪兽区域送去墓地的场合，可以从以下效果选择1个发动。
-- ●以自己场上1只「炼装」怪兽为对象才能发动。这张卡当作攻击力上升1000的装备卡使用给那只怪兽装备。
-- ●以自己场上1张「炼装」卡为对象才能发动。那张卡破坏，这张卡特殊召唤。
function c61728808.initial_effect(c)
	-- 定义连接召唤手续：需要2只「炼装」怪兽作为连接素材
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkSetCard,0xe1),2,2)
	c:EnableReviveLimit()
	-- ●以自己场上1只「炼装」怪兽为对象才能发动。这张卡当作攻击力上升1000的装备卡使用给那只怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(61728808,0))  --"这张卡当作装备卡装备"
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,61728808)
	e1:SetCondition(c61728808.condition)
	e1:SetTarget(c61728808.eqtg)
	e1:SetOperation(c61728808.eqop)
	c:RegisterEffect(e1)
	-- ●以自己场上1张「炼装」卡为对象才能发动。那张卡破坏，这张卡特殊召唤。（脚本缺陷：e2的SetCategory仅写了CATEGORY_SPECIAL_SUMMON，漏标了CATEGORY_DESTROY）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(61728808,1))  --"这张卡特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,61728808)
	e2:SetCondition(c61728808.condition)
	e2:SetTarget(c61728808.sptg)
	e2:SetOperation(c61728808.spop)
	c:RegisterEffect(e2)
end
-- 发动条件：这张卡是从怪兽区域因效果被送去墓地的场合，且满足自己场上唯一性检查及未被禁止
function c61728808.condition(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsReason(REASON_EFFECT) and c:CheckUniqueOnField(tp) and not c:IsForbidden()
end
-- 装备对象过滤条件：表侧表示的「炼装」怪兽
function c61728808.eqfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xe1)
end
-- ①第1个分支效果的取对象及发动前处理：检查自己魔法与陷阱区域有空位且存在可作为对象的表侧表示「炼装」怪兽
function c61728808.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c61728808.eqfilter(chkc) end
	-- 检查自己魔法与陷阱区域是否还有空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己怪兽区域是否存在可成为对象的表侧表示「炼装」怪兽
		and Duel.IsExistingTarget(c61728808.eqfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示玩家选择要装备的对象怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 选择自己场上1只表侧表示的「炼装」怪兽作为对象
	Duel.SelectTarget(tp,c61728808.eqfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 声明本次效果操作涉及从墓地离开（此卡本身）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
-- ①第1个分支效果的处理：将墓地的这张卡作为攻击力上升1000的装备卡装备给目标怪兽
function c61728808.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 若魔陷区无空位、对象控制权变化、变为里侧表示或已不再与效果相关联则中止处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or not tc:IsControler(tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) then return end
	if not c:CheckUniqueOnField(tp) or c:IsForbidden() then return end
	-- 将这张卡作为装备卡装备给目标怪兽；若装备失败则中止
	if not Duel.Equip(tp,c,tc) then return end
	-- 赋予装备限制效果，仅允许这张卡装备给原本选定的目标怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c61728808.eqlimit)
	e1:SetLabelObject(tc)
	c:RegisterEffect(e1)
	-- 这张卡当作攻击力上升1000的装备卡使用（为装备怪兽提供+1000攻击力）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(1000)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e2)
end
-- 装备限制判断：仅当目标怪兽为注册时记录的tc时允许装备
function c61728808.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- 破坏对象过滤条件：表侧表示的「炼装」卡，且将其破坏离场后自己怪兽区域有可用空位
function c61728808.desfilter(c,tp)
	-- 检查卡为表侧表示的「炼装」卡且其离场后自己有可用的怪兽区域位置
	return c:IsFaceup() and c:IsSetCard(0xe1) and Duel.GetMZoneCount(tp,c)>0
end
-- ①第2个分支效果的取对象及发动前处理：检查自己场上存在满足条件的「炼装」卡且自身可以特殊召唤
function c61728808.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and c61728808.desfilter(chkc,tp) end
	-- 检查自己场上是否存在可被破坏并腾出怪兽区空位的表侧表示「炼装」卡
	if chk==0 then return Duel.IsExistingTarget(c61728808.desfilter,tp,LOCATION_ONFIELD,0,1,nil,tp)
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 提示玩家选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 选择自己场上1张表侧表示且离场后能腾出空位的「炼装」卡作为对象
	local g=Duel.SelectTarget(tp,c61728808.desfilter,tp,LOCATION_ONFIELD,0,1,1,nil,tp)
	-- 声明本次效果将破坏选定的对象卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 声明本次效果将特殊召唤自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①第2个分支效果的处理：若对象卡仍与效果相关联，将其破坏并特殊召唤墓地的自身
function c61728808.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡
	local tc=Duel.GetFirstTarget()
	-- 若对象卡仍与效果相关联则以效果破坏它（真实缺陷YGO402：e2的SetCategory漏标了CATEGORY_DESTROY，仅设置了CATEGORY_SPECIAL_SUMMON；虽SetOperationInfo已声明CATEGORY_DESTROY，但依赖Effect.GetCategory的判断会遗漏破坏分类，应改为CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON）
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)~=0 then
		local c=e:GetHandler()
		if c:IsRelateToEffect(e) then
			-- 在自己场上以表侧表示特殊召唤自身
			Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
