--セリオンズ“リーパー”ファム
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己墓地1只「兽带斗神」怪兽或者水族怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽当作装备卡使用给这张卡装备。
-- ②：对方回合，以自己的魔法与陷阱区域1张「兽带斗神」卡和对方场上1张卡为对象才能发动。那些卡回到持有者手卡。
-- ③：有这张卡装备的「兽带斗神」怪兽攻击力上升700，得到这个卡名的②的效果。
local s,id,o=GetID()
-- 注册卡片c21727231的全部效果：e1为手卡起动特召并装备（①），e2为对方回合二速弹卡（②），e3为装备时赋予装备怪兽②效果（③），e4为装备时提升「兽带斗神」装备怪兽700攻击力（③）
function c21727231.initial_effect(c)
	-- ①：以自己墓地1只「兽带斗神」怪兽或者水族怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽当作装备卡使用给这张卡装备。（另：脚本eqfilter及spop第65行缺少not IsForbidden()校验，详见id 19）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(21727231,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,21727231)
	e1:SetTarget(c21727231.sptg)
	e1:SetOperation(c21727231.spop)
	c:RegisterEffect(e1)
	-- ②：对方回合，以自己的魔法与陷阱区域1张「兽带斗神」卡和对方场上1张卡为对象才能发动。那些卡回到持有者手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(21727231,1))  --"双方卡回到手卡（兽带斗神“跃鱼”霹雳一）"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,21727231+o)
	e2:SetCondition(c21727231.thcon)
	e2:SetTarget(c21727231.thtg)
	e2:SetOperation(c21727231.thop)
	c:RegisterEffect(e2)
	-- ③：有这张卡装备的「兽带斗神」怪兽……得到这个卡名的②的效果。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e3:SetTarget(c21727231.eftg)
	e3:SetLabelObject(e2)
	c:RegisterEffect(e3)
	-- ③：有这张卡装备的「兽带斗神」怪兽攻击力上升700
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_UPDATE_ATTACK)
	e4:SetValue(700)
	e4:SetCondition(c21727231.atkcon)
	c:RegisterEffect(e4)
end
-- 定义①效果的装备对象过滤函数eqfilter：筛选水族或「兽带斗神」（0x179）字段的怪兽，且满足tp方场上唯一性检查CheckUniqueOnField；注意缺少not c:IsForbidden()校验
function c21727231.eqfilter(c,tp)
	return (c:IsRace(RACE_AQUA) or c:IsSetCard(0x179)) and c:IsType(TYPE_MONSTER) and c:CheckUniqueOnField(tp)
end
-- 定义①效果的对象校验与选取函数sptg：检查对象转移合法性，并确认发动时存在可用怪兽区、魔陷区、墓地可装备对象且本卡可特殊召唤
function c21727231.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c21727231.eqfilter(chkc,tp) and chkc:IsControler(tp) end
	-- 检查自己场上是否至少有1个可用怪兽区和1个可用魔陷区
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己墓地是否存在至少1只满足eqfilter且可成为对象的怪兽
		and Duel.IsExistingTarget(c21727231.eqfilter,tp,LOCATION_GRAVE,0,1,nil,tp)
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向发动玩家发送选择提示信息「请选择要装备的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让发动玩家从自己墓地选择1只满足eqfilter的怪兽作为对象
	local sg=Duel.SelectTarget(tp,c21727231.eqfilter,tp,LOCATION_GRAVE,0,1,1,nil,tp)
	-- 设置操作信息：预计有1张对象卡离开墓地
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,sg,1,0,0)
	-- 设置操作信息：预计特殊召唤1只本卡
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的处理函数spop：先将本卡从手卡特殊召唤，成功后若对象仍与本效果有联系且有空余魔陷区，则将其当作装备卡装备给本卡并注册装备限制；【缺陷】Duel.Equip前缺少not tc:IsForbidden()校验
function c21727231.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自己场上仍有空余怪兽区且本卡仍与本效果有联系
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsRelateToEffect(e)
		-- 尝试将本卡以表侧表示特殊召唤到自己场上，并确认特殊召唤成功
		and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取①效果在发动时指定的墓地对象怪兽
		local tc=Duel.GetFirstTarget()
		-- 检查对象怪兽仍与本效果有联系且自己魔陷区仍有空余位置
		if tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
			-- 【真实脚本缺陷 YGO382】将墓地对象怪兽tc当作装备卡装备给本卡，但eqfilter及此处均缺少not IsForbidden()校验；经核实ocgcore的operations.cpp中field::equip不检查STATUS_FORBIDDEN，违背禁止令相关裁定（fid=14185/14310），可能导致被禁止令宣言的怪兽仍被当作装备卡置入场上；应在eqfilter与spop中补充not IsForbidden()判断
			Duel.Equip(tp,tc,c,false)
			-- 为装备后的怪兽注册仅能装备给本卡（owner）的装备限制效果
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(c21727231.eqlimit)
			tc:RegisterEffect(e1)
		end
	end
end
-- 定义装备限制函数eqlimit：仅允许装备在作为效果owner的本卡上
function c21727231.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 定义②效果的发动条件函数thcon：仅在对方回合可以发动
function c21727231.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合玩家是否为对方（1-tp）
	return Duel.GetTurnPlayer()==1-tp
end
-- 定义②效果自己场上的对象过滤函数filter：筛选表侧表示、属于「兽带斗神」（0x179）字段、位于主要魔陷区（序号<5）且可返回手卡的卡
function c21727231.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x179) and c:GetSequence()<5 and c:IsAbleToHand()
end
-- 定义②效果的对象校验函数thtg：禁止对象转移（if chkc then return false end），并检查双方是否各存在合法目标卡
function c21727231.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检查自己主要魔陷区是否存在满足filter且可成为对象的「兽带斗神」卡
	if chk==0 then return Duel.IsExistingTarget(c21727231.filter,tp,LOCATION_SZONE,0,1,nil)
		-- 检查对方场上是否存在至少1张可返回手卡且可成为对象的卡
		and Duel.IsExistingTarget(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向对方提示发动玩家选择发动了②效果
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 向发动玩家发送选择提示信息「请选择要返回手牌的卡」（选择自己卡）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让发动玩家从自己主要魔陷区选择1张满足filter的卡作为对象
	local g1=Duel.SelectTarget(tp,c21727231.filter,tp,LOCATION_SZONE,0,1,1,nil)
	-- 向发动玩家发送选择提示信息「请选择要返回手牌的卡」（选择对方卡）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让发动玩家从对方场上选择1张可返回手卡的卡作为对象
	local g2=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,1,nil)
	g1:Merge(g2)
	-- 设置操作信息：预计将所选2张对象卡返回手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g1,2,0,0)
end
-- 定义②效果的处理函数thop：筛选出仍与本效果有联系的对象卡并将其返回持有者手卡
function c21727231.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的全部对象卡
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tg=g:Filter(Card.IsRelateToEffect,nil,e)
	if tg:GetCount()>0 then
		-- 将仍与本效果有联系的对象卡以效果原因返回持有者手卡
		Duel.SendtoHand(tg,nil,REASON_EFFECT)
	end
end
-- 定义③效果的赋予对象过滤函数eftg：判定场上是否属于装备着本卡的「兽带斗神」怪兽
function c21727231.eftg(e,c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x179) and c:GetEquipGroup():IsContains(e:GetHandler())
end
-- 定义③效果攻击力上升的条件函数atkcon：检查当前装备了本卡的怪兽存在且属于「兽带斗神」字段
function c21727231.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	return ec and ec:IsSetCard(0x179)
end
