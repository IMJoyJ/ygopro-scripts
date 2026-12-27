--セリオンズ“キング”レギュラス
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己墓地1只「兽带斗神」怪兽或机械族怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽当作装备魔法卡使用给这张卡装备。
-- ②：对方把效果发动时，从自己的手卡·场上（表侧表示）把1张「兽带斗神」怪兽卡送去墓地才能发动。那个效果无效。
-- ③：有这张卡装备的「兽带斗神」怪兽攻击力上升700，得到这个卡名的②的效果。
local s,id,o=GetID()
-- 初始化注册「兽带斗神“王者”轩辕十四」的①特殊召唤并装备效果(e1)、②无效对方效果(e2)、③赋予装备怪兽②效果(e3)与攻击力上升700(e4)
function c10604644.initial_effect(c)
	-- ①：以自己墓地1只「兽带斗神」怪兽或机械族怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽当作装备魔法卡使用给这张卡装备。（注：spop中Duel.Equip缺少IsForbidden校验）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(10604644,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,10604644)
	e1:SetTarget(c10604644.sptg)
	e1:SetOperation(c10604644.spop)
	c:RegisterEffect(e1)
	-- ②：对方把效果发动时，从自己的手卡·场上（表侧表示）把1张「兽带斗神」怪兽卡送去墓地才能发动。那个效果无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(10604644,1))  --"对方效果无效（兽带斗神“王者”轩辕十四）"
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,10604644+o)
	e2:SetCondition(c10604644.discon)
	e2:SetCost(c10604644.discost)
	e2:SetTarget(c10604644.distg)
	e2:SetOperation(c10604644.disop)
	c:RegisterEffect(e2)
	-- ③：有这张卡装备的「兽带斗神」怪兽得到这个卡名的②的效果。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e3:SetTarget(c10604644.eftg)
	e3:SetLabelObject(e2)
	c:RegisterEffect(e3)
	-- ③：有这张卡装备的「兽带斗神」怪兽攻击力上升700。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_UPDATE_ATTACK)
	e4:SetValue(700)
	e4:SetCondition(c10604644.atkcon)
	c:RegisterEffect(e4)
end
-- 装备对象过滤条件：机械族或「兽带斗神」(0x179)的怪兽，且满足场上唯一性检查(CheckUniqueOnField)（注：未校验not c:IsForbidden()）
function c10604644.eqfilter(c,tp)
	return (c:IsRace(RACE_MACHINE) or c:IsSetCard(0x179)) and c:IsType(TYPE_MONSTER) and c:CheckUniqueOnField(tp)
end
-- ①发动前检查与取对象：校验对象是否在自己墓地、主要怪兽区与魔陷区各有空位、存在合法目标且自身可特殊召唤
function c10604644.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c10604644.eqfilter(chkc,tp) and chkc:IsControler(tp) end
	-- 检查自己主要怪兽区和魔陷区是否各有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己墓地是否存在至少1张满足eqfilter条件且可作为对象的卡
		and Duel.IsExistingTarget(c10604644.eqfilter,tp,LOCATION_GRAVE,0,1,nil,tp)
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向tp发送选择提示消息：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让tp从自己墓地选择1张满足eqfilter条件的卡作为效果对象
	local sg=Duel.SelectTarget(tp,c10604644.eqfilter,tp,LOCATION_GRAVE,0,1,1,nil,tp)
	-- 设置操作信息：涉及离开墓地(CATEGORY_LEAVE_GRAVE)的对象为sg
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,sg,1,0,0)
	-- 设置操作信息：将自身特殊召唤(CATEGORY_SPECIAL_SUMMON)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理：确认怪兽区有空位且自身仍与效果关联，将自身表侧表示特殊召唤后，将对象怪兽作为装备卡装备给自身并赋予装备对象限制（缺陷：Duel.Equip前缺少not tc:IsForbidden()校验）
function c10604644.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自己主要怪兽区是否有空位且自身仍与该效果关联
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsRelateToEffect(e)
		-- 将自身以表侧表示特殊召唤到自己场上并确认特殊召唤成功
		and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取发动时指定的墓地对象卡
		local tc=Duel.GetFirstTarget()
		-- 确认对象卡仍与效果关联且自己魔陷区有空位
		if tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
			-- 将对象怪兽作为装备魔法卡装备给自身(不改变原表示形式参数up=false)；【缺陷/YGO382】eqfilter与此处均缺少not tc:IsForbidden()校验，ocgcore field::equip不检查STATUS_FORBIDDEN，受《禁止令》等影响时仍可能将禁止卡从墓地置入场上装备，违背裁定fid=14185/14310
			Duel.Equip(tp,tc,c,false)
			-- 为装备卡tc注册仅能装备给效果owner(轩辕十四)的装备限制效果，离场或变为里侧等时重置
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(c10604644.eqlimit)
			tc:RegisterEffect(e1)
		end
	end
end
-- 装备限制判定函数：仅允许装备给e:GetOwner()即这张卡
function c10604644.eqlimit(e,c)
	return e:GetOwner()==c
end
-- ②发动条件：对方玩家(1-tp)发动了效果
function c10604644.discon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp
end
-- ②代价过滤条件：「兽带斗神」(0x179)的原本为怪兽卡的卡且可作为代价送去墓地
function c10604644.cfilter(c)
	return c:IsSetCard(0x179) and bit.band(c:GetOriginalType(),TYPE_MONSTER)~=0 and c:IsAbleToGraveAsCost()
end
-- ②发动代价：检查并从自己手卡或场上表侧表示选择1张满足cfilter条件的卡送去墓地
function c10604644.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价检查：确认自己手卡·场上是否存在至少1张可作为代价送去墓地的「兽带斗神」怪兽卡
	if chk==0 then return Duel.IsExistingMatchingCard(c10604644.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,nil) end
	-- 向tp发送选择提示消息：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让tp从手卡或场上选择1张满足cfilter条件的卡
	local g=Duel.SelectMatchingCard(tp,c10604644.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil)
	-- 将选中的卡以代价原因(REASON_COST)送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- ②发动前检查与操作信息设置：向对方提示已发动的效果并上报使eg无效的操作信息
function c10604644.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向对方(1-tp)提示已发动的效果描述
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置操作信息：使对方发动的效果eg无效(CATEGORY_DISABLE)
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- ②效果处理：使连锁ev的效果无效
function c10604644.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁ev的那个效果无效
	Duel.NegateEffect(ev)
end
-- ③赋予效果适用对象判定：装备了这张卡的「兽带斗神」(0x179)怪兽
function c10604644.eftg(e,c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x179) and c:GetEquipGroup():IsContains(e:GetHandler())
end
-- ③攻击力增益生效条件：这张卡正在装备的怪兽存在且属于「兽带斗神」(0x179)
function c10604644.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	return ec and ec:IsSetCard(0x179)
end
