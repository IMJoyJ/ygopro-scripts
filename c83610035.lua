--セリオンズ“リリー”ボレア
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己墓地1只「兽带斗神」怪兽或者植物族怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽当作装备卡使用给这张卡装备。
-- ②：从自己的手卡·场上把1张卡送去墓地才能发动。从卡组把1张「兽带斗神」魔法·陷阱卡加入手卡。
-- ③：有这张卡装备的「兽带斗神」怪兽攻击力上升700，得到这个卡名的②的效果。
local s,id,o=GetID()
-- 初始化「兽带斗神“百合”胃宿二」的效果：注册①手卡特召并装备墓地怪兽、②送墓检索、③作为装备卡时赋予「兽带斗神」②效果及提升700攻击力。
function c83610035.initial_effect(c)
	-- ①：以自己墓地1只「兽带斗神」怪兽或者植物族怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽当作装备卡使用给这张卡装备。（注意脚本缺陷：c83610035.eqfilter 缺少 not c:IsForbidden() 校验，详见第 62 行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(83610035,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,83610035)
	e1:SetTarget(c83610035.sptg)
	e1:SetOperation(c83610035.spop)
	c:RegisterEffect(e1)
	-- ②：从自己的手卡·场上把1张卡送去墓地才能发动。从卡组把1张「兽带斗神」魔法·陷阱卡加入手卡。（与装备时赋予的效果共用卡名1回合1次限制）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(83610035,1))  --"卡组检索（兽带斗神“百合”胃宿二）"
	e2:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,83610035+o)
	e2:SetCost(c83610035.thcost)
	e2:SetTarget(c83610035.thtg)
	e2:SetOperation(c83610035.thop)
	c:RegisterEffect(e2)
	-- ③（赋予效果部分）：有这张卡装备的「兽带斗神」怪兽得到这个卡名的②的效果。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e3:SetTarget(c83610035.eftg)
	e3:SetLabelObject(e2)
	c:RegisterEffect(e3)
	-- ③（攻守变化部分）：有这张卡装备的「兽带斗神」怪兽攻击力上升700。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_UPDATE_ATTACK)
	e4:SetValue(700)
	e4:SetCondition(c83610035.atkcon)
	c:RegisterEffect(e4)
end
-- ①效果的装备对象过滤：筛选植物族或「兽带斗神」怪兽，且满足自己场上的唯一性限制（CheckUniqueOnField）。（脚本缺陷：缺少 not c:IsForbidden() 校验，墓地卡片经 Duel.Equip 置入场上可能绕过「禁止令」等禁止状态）
function c83610035.eqfilter(c,tp)
	return (c:IsRace(RACE_PLANT) or c:IsSetCard(0x179)) and c:IsType(TYPE_MONSTER) and c:CheckUniqueOnField(tp)
end
-- ①效果的目标检查与取对象：确认怪兽区和魔陷区各有空位、墓地有合法装备对象且自身能从手卡特殊召唤，然后选择1只作为对象并登记操作信息。
function c83610035.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c83610035.eqfilter(chkc,tp) and chkc:IsControler(tp) end
	-- 检查自己主要怪兽区和魔陷区是否都至少有1个空位（用于特召自身和装备对象）。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己墓地是否存在至少1只可成为对象的「兽带斗神」或植物族怪兽。
		and Duel.IsExistingTarget(c83610035.eqfilter,tp,LOCATION_GRAVE,0,1,nil,tp)
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 提示自己玩家选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从自己墓地选择1只符合条件的怪兽作为本次效果的对象。
	local sg=Duel.SelectTarget(tp,c83610035.eqfilter,tp,LOCATION_GRAVE,0,1,1,nil,tp)
	-- 设置涉及墓地卡片移动的操作信息（用于王家长眠之谷等效果的判定）。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,sg,1,0,0)
	-- 设置将自身特殊召唤的操作信息（用于神之警告、增殖的G等效果的判定）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理：若怪兽区有空位且自身仍关联本效果，从手卡特殊召唤自身；成功后再确认对象关联及魔陷区空位，将对象当作装备卡装备给自身并赋予装备限制。（注意：Equip 前缺少 not c:IsForbidden() 校验）
function c83610035.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 结算时检查自己怪兽区仍有空位，且这张卡仍与本效果关联（未离开手卡）。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsRelateToEffect(e)
		-- 将这张卡以表侧表示从手卡特殊召唤到自己场上，并确认特殊召唤成功。
		and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取发动时指定的墓地对象卡。
		local tc=Duel.GetFirstTarget()
		-- 检查对象卡仍与本效果关联（仍在墓地），且自己魔陷区仍有空位。
		if tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
			-- 把对象怪兽当作装备卡装备给这张卡（up=false 保持原表侧/里侧设置）。【脚本缺陷 YGO382】场外（墓地）卡经 Duel.Equip 作为装备卡置入场上，但 c83610035.eqfilter 缺少 not c:IsForbidden() 校验；ocgcore 的 field::equip 不检查 STATUS_FORBIDDEN，可能导致受「禁止令」影响的卡仍被错误装备（违背裁定 fid=14185/14310）。正确思路：在 eqfilter 中补加 not c:IsForbidden()，或在结算 Equip 前检查。
			Duel.Equip(tp,tc,c,false)
			-- 给当作装备卡的怪兽附加装备对象限制效果，限定其只能装备给这张卡（owner），离场或翻里时重置。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(c83610035.eqlimit)
			tc:RegisterEffect(e1)
		end
	end
end
-- 装备限制判定回调：仅允许装备给效果拥有者（即这张卡自身）。
function c83610035.eqlimit(e,c)
	return e:GetOwner()==c
end
-- ②效果的代价：检查并从自己的手卡或场上选择1张能作为代价送去墓地的卡，送去墓地。
function c83610035.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡或场上是否存在至少1张可作为代价送去墓地的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,nil) end
	-- 提示自己玩家选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己的手卡或场上选择1张可作为代价送去墓地的卡。
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil)
	-- 将选中的卡以代价原因送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- ②效果的检索过滤：筛选卡名含有「兽带斗神」、可加入手卡的魔法·陷阱卡。
function c83610035.thfilter(c)
	return c:IsSetCard(0x179) and c:IsAbleToHand() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- ②效果的目标检查：确认卡组存在可检索的「兽带斗神」魔陷卡，提示对方所选效果并登记检索操作信息。
function c83610035.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张可加入手卡的「兽带斗神」魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c83610035.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向对方提示自己选择了本效果的描述。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置本次连锁的操作信息：预计从自己卡组将1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理：从卡组选1张「兽带斗神」魔法·陷阱卡加入手卡，并给对方确认。
function c83610035.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示自己玩家选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1张可加入手卡的「兽带斗神」魔法·陷阱卡。
	local g=Duel.SelectMatchingCard(tp,c83610035.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果原因加入持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示刚加入手卡的卡。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ③赋予效果的适用目标判定：必须是「兽带斗神」怪兽且其装备卡片组包含这张卡。
function c83610035.eftg(e,c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x179) and c:GetEquipGroup():IsContains(e:GetHandler())
end
-- ③攻击力上升效果的生效条件：获取这张卡的装备对象，且该对象必须是「兽带斗神」怪兽。
function c83610035.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	return ec and ec:IsSetCard(0x179)
end
