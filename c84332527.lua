--セリオンズ“ブルズ”アイン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己墓地1只「兽带斗神」怪兽或者战士族怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽当作装备卡使用给这张卡装备。
-- ②：以自己场上1张「兽带斗神」卡和对方场上1张卡为对象才能发动。那些卡破坏。
-- ③：有这张卡装备的「兽带斗神」怪兽攻击力上升700，得到这个卡名的②的效果。
local s,id,o=GetID()
-- 初始化卡片效果：注册手卡特召并装备的①效果、场上破坏的②效果、装备时赋予②效果的③效果以及装备加攻700的③效果
function c84332527.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：以自己墓地1只「兽带斗神」怪兽或者战士族怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽当作装备卡使用给这张卡装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(84332527,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,84332527)
	e1:SetTarget(c84332527.sptg)
	e1:SetOperation(c84332527.spop)
	c:RegisterEffect(e1)
	-- ②：以自己场上1张「兽带斗神」卡和对方场上1张卡为对象才能发动。那些卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(84332527,1))  --"双方卡破坏（兽带斗神“公牛”毕宿一）"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,84332527+o)
	e2:SetTarget(c84332527.destg)
	e2:SetOperation(c84332527.desop)
	c:RegisterEffect(e2)
	-- ③：有这张卡装备的「兽带斗神」怪兽……得到这个卡名的②的效果。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e3:SetTarget(c84332527.eftg)
	e3:SetLabelObject(e2)
	c:RegisterEffect(e3)
	-- ③：有这张卡装备的「兽带斗神」怪兽攻击力上升700
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_UPDATE_ATTACK)
	e4:SetValue(700)
	e4:SetCondition(c84332527.atkcon)
	c:RegisterEffect(e4)
end
-- 墓地装备对象过滤：必须是「兽带斗神」或战士族怪兽，且满足CheckUniqueOnField校验（注意：此处与spop中均遗漏了 not c:IsForbidden() 校验）
function c84332527.eqfilter(c,tp)
	return (c:IsRace(RACE_WARRIOR) or c:IsSetCard(0x179)) and c:IsType(TYPE_MONSTER) and c:CheckUniqueOnField(tp)
end
-- 效果①的发动校验与取对象处理：检查怪兽区与魔陷区空位、墓地合法装备对象以及自身能否特殊召唤，并取对象登记操作信息
function c84332527.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c84332527.eqfilter(chkc,tp) and chkc:IsControler(tp) end
	-- 发动前提检查：自己怪兽区域至少有1个空位且魔陷区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己墓地是否存在至少1只满足eqfilter且可成为效果对象的怪兽
		and Duel.IsExistingTarget(c84332527.eqfilter,tp,LOCATION_GRAVE,0,1,nil,tp)
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向自己玩家发送提示：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让自己从己方墓地选择1只满足eqfilter的怪兽并设为效果对象
	local sg=Duel.SelectTarget(tp,c84332527.eqfilter,tp,LOCATION_GRAVE,0,1,1,nil,tp)
	-- 设置当前连锁的操作信息：涉及让所选的1张卡离开墓地（用于王家长眠之谷等检测）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,sg,1,0,0)
	-- 设置当前连锁的操作信息：特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果①的效果处理：将自身从手卡特殊召唤成功后，将目标墓地怪兽当作装备卡装备给自身并赋予装备限制
function c84332527.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自己怪兽区域仍有空位且这张卡仍与该效果保持联系
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsRelateToEffect(e)
		-- 将这张卡从手卡表侧表示特殊召唤到自己场上，并确认特殊召唤成功
		and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取当前连锁指定的墓地装备对象怪兽
		local tc=Duel.GetFirstTarget()
		-- 检查目标怪兽仍与效果保持联系且自己魔陷区域仍有空位
		if tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
			-- 【脚本缺陷/YGO382】场外卡（墓地怪兽）经 Duel.Equip 置入场上作为装备卡，但 eqfilter 与此处均缺少 not c:IsForbidden() 校验。ocgcore 的 field::equip 不检查 STATUS_FORBIDDEN，CheckUniqueOnField 遇 STATUS_FORBIDDEN 也会直接放行（违背禁止令裁定 fid=14185/14310），导致受《禁止令》影响声明的卡仍会被错误装备上场。应在 eqfilter 与装备前校验 not c:IsForbidden()。
			Duel.Equip(tp,tc,c,false)
			-- 作为对象的怪兽当作装备卡使用给这张卡装备。（赋予仅限装备给这张卡自身的装备限制效果）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(c84332527.eqlimit)
			tc:RegisterEffect(e1)
		end
	end
end
-- 装备限制函数：仅允许装备给效果的Owner即「兽带斗神“公牛”毕宿一」自身
function c84332527.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 效果②的己方目标过滤：表侧表示的「兽带斗神」卡
function c84332527.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x179)
end
-- 效果②的发动校验与取对象处理：不支持外部转对象，检查自己场上有表侧「兽带斗神」卡且对方场上有卡
function c84332527.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 发动前提检查：自己场上存在至少1张表侧表示且可成为效果对象的「兽带斗神」卡
	if chk==0 then return Duel.IsExistingTarget(c84332527.filter,tp,LOCATION_ONFIELD,0,1,nil)
		-- 检查对方场上存在至少1张可成为效果对象的卡
		and Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向对方提示自己选择发动了该效果的描述
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 向自己玩家发送提示：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己从己方场上选择1张表侧表示的「兽带斗神」卡并设为效果对象
	local g1=Duel.SelectTarget(tp,c84332527.filter,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 向自己玩家发送提示：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己从对方场上选择1张卡并设为效果对象
	local g2=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
	g1:Merge(g2)
	-- 设置当前连锁的操作信息：预计破坏所选的2张对象卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g1,2,0,0)
end
-- 效果②的效果处理：获取当前连锁的全部对象卡，筛出仍与该效果保持联系的卡后全部破坏
function c84332527.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的全部对象卡片组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tg=g:Filter(Card.IsRelateToEffect,nil,e)
	if tg:GetCount()>0 then
		-- 以效果原因破坏所有仍与该效果保持联系的对象卡
		Duel.Destroy(tg,REASON_EFFECT)
	end
end
-- 效果③的授予目标过滤：场上表侧装备了这张卡的「兽带斗神」怪兽
function c84332527.eftg(e,c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x179) and c:GetEquipGroup():IsContains(e:GetHandler())
end
-- 效果③的攻击力上升条件：这张卡存在装备对象且装备对象是「兽带斗神」怪兽
function c84332527.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	return ec and ec:IsSetCard(0x179)
end
