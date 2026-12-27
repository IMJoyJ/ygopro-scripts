--セリオンズ“デューク”ユール
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：以自己墓地1只「兽带斗神」怪兽或者念动力族怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽当作装备卡使用给这张卡装备。
-- ②：只要自己场上有装备卡存在，自己场上的「兽带斗神」怪兽不会被对方的效果破坏。
-- ③：有这张卡装备的「兽带斗神」怪兽攻击力上升700，得到这个卡名的②的效果。
function c57111330.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：以自己墓地1只「兽带斗神」怪兽或者念动力族怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽当作装备卡使用给这张卡装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(57111330,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,57111330)
	e1:SetTarget(c57111330.sptg)
	e1:SetOperation(c57111330.spop)
	c:RegisterEffect(e1)
	-- ②：只要自己场上有装备卡存在，自己场上的「兽带斗神」怪兽不会被对方的效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c57111330.indcon)
	e2:SetTarget(c57111330.indtg)
	-- 设定效果值为仅防止被对方玩家的卡的效果破坏（rp==1-e:GetHandlerPlayer()）
	e2:SetValue(aux.indoval)
	c:RegisterEffect(e2)
	-- ③：有这张卡装备的「兽带斗神」怪兽攻击力上升700，得到这个卡名的②的效果。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e3:SetTarget(c57111330.eftg)
	e3:SetLabelObject(e2)
	c:RegisterEffect(e3)
	-- ③：有这张卡装备的「兽带斗神」怪兽攻击力上升700
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_UPDATE_ATTACK)
	e4:SetValue(700)
	e4:SetCondition(c57111330.atkcon)
	c:RegisterEffect(e4)
end
-- 过滤自己墓地可作为装备卡使用的「兽带斗神」怪兽或念动力族怪兽，并检查场上唯一性（注意：此处漏检 not c:IsForbidden()，见第60行缺陷说明）
function c57111330.eqfilter(c,tp)
	return (c:IsRace(RACE_PSYCHO) or c:IsSetCard(0x179)) and c:IsType(TYPE_MONSTER) and c:CheckUniqueOnField(tp)
end
-- ①效果的发动检测与取对象处理：检查怪兽区与魔陷区空位、墓地是否存在合法对象及自身能否特召，并选择1只对象注册操作信息
function c57111330.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c57111330.eqfilter(chkc,tp) and chkc:IsControler(tp) end
	-- 检查自己怪兽区与魔法陷阱区是否各至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己墓地是否存在至少1只满足 eqfilter 且可作为对象的怪兽
		and Duel.IsExistingTarget(c57111330.eqfilter,tp,LOCATION_GRAVE,0,1,nil,tp)
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向己方客户端发送选择提示：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从自己墓地选择1只满足条件的怪兽作为本次效果的对象
	local sg=Duel.SelectTarget(tp,c57111330.eqfilter,tp,LOCATION_GRAVE,0,1,1,nil,tp)
	-- 登记本次连锁涉及离开墓地的卡片信息（所选对象1张），供王家长眠之谷等检测
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,sg,1,0,0)
	-- 登记本次连锁包含将手卡的自身特殊召唤的操作信息（1张）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：特殊召唤自身成功后，将仍与效果关联的对象怪兽当作装备卡装备给自身并赋予装备对象限制
function c57111330.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自己怪兽区仍有空位且自身卡仍与当前效果保持联系
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsRelateToEffect(e)
		-- 将自身以表侧表示特殊召唤到自己场上，并确认特殊召唤成功
		and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 取得发动时选择的墓地对象怪兽
		local tc=Duel.GetFirstTarget()
		-- 确认对象怪兽仍与当前效果保持联系且自己魔法陷阱区仍有空位（此处漏检 not tc:IsForbidden()）
		if tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
			-- 【缺陷 YGO382】将墓地对象怪兽当作装备卡装备给自身（保持原表示形式参数 up=false），但 eqfilter 与此处均缺少 not c:IsForbidden() / not tc:IsForbidden() 校验；ocgcore 底层装备逻辑不检 STATUS_FORBIDDEN，对象处于「禁止令」等禁止状态时仍会被非法置入场上装备（违背裁定 fid=14185/14310），应在 eqfilter 与 spop 补上 not IsForbidden() 判断
			Duel.Equip(tp,tc,c,false)
			-- 作为对象的怪兽当作装备卡使用给这张卡装备（注册装备对象限制效果，仅允许装备给本效果的拥有者即这张卡）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(c57111330.eqlimit)
			tc:RegisterEffect(e1)
		end
	end
end
-- 装备对象限制回调函数：仅当目标怪兽 c 等于本效果拥有者（竺域星自身）时保持装备关系
function c57111330.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 过滤场上作为装备卡存在的卡：正装备在怪兽上的卡，或表侧表示的装备魔法卡
function c57111330.indcfilter(c)
	return c:GetEquipTarget() or c:IsFaceup() and c:IsType(TYPE_EQUIP)
end
-- ②效果的适用条件：检查自己场上是否存在装备卡
function c57111330.indcon(e)
	-- 判定自己场上（怪兽区与魔陷区）是否存在至少1张满足 indcfilter 的装备卡
	return Duel.IsExistingMatchingCard(c57111330.indcfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
end
-- ②效果的适用对象过滤：仅影响「兽带斗神」怪兽
function c57111330.indtg(e,c)
	return c:IsSetCard(0x179)
end
-- ③效果的授予对象过滤：对方或自己场上的表侧「兽带斗神」怪兽，且该怪兽的装备组包含这张卡自身
function c57111330.eftg(e,c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x179) and c:GetEquipGroup():IsContains(e:GetHandler())
end
-- ③效果的攻击力上升条件：这张卡正在装备的怪兽存在且属于「兽带斗神」字段
function c57111330.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	return ec and ec:IsSetCard(0x179)
end
