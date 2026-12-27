--TG スクリュー・サーペント
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤的场合，以除「科技属 螺旋桨蛇」外的自己墓地1只4星以下的「科技属」怪兽为对象才能发动。那只怪兽特殊召唤。这个效果特殊召唤的怪兽的效果无效化。
-- ②：把墓地的这张卡除外，以自己场上1只「科技属」怪兽为对象才能发动。那只怪兽的等级直到回合结束时上升或下降1星。
function c11234702.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡召唤·特殊召唤的场合，以除「科技属 螺旋桨蛇」外的自己墓地1只4星以下的「科技属」怪兽为对象才能发动。那只怪兽特殊召唤。这个效果特殊召唤的怪兽的效果无效化。（注：e2克隆本效果以覆盖特殊召唤成功时）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,11234702)
	e1:SetTarget(c11234702.sptg)
	e1:SetOperation(c11234702.spop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合只能使用1次。②：把墓地的这张卡除外，以自己场上1只「科技属」怪兽为对象才能发动。那只怪兽的等级直到回合结束时上升或下降1星。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(11234702,0))
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,11234703)
	-- 使用aux.bfgcost将墓地的这张卡本身除外作为②效果的发动代价
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(c11234702.lvtg)
	e3:SetOperation(c11234702.lvop)
	c:RegisterEffect(e3)
end
-- 定义①效果的苏生对象过滤条件：「科技属」(0x27)字段、4星以下、非「科技属 螺旋桨蛇」(11234702)且可被特殊召唤
function c11234702.spfilter(c,e,tp)
	return c:IsSetCard(0x27) and c:IsLevelBelow(4) and not c:IsCode(11234702) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的target函数：校验对象转移条件、检查怪兽区空位及墓地合法对象
function c11234702.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c11234702.spfilter(chkc,e,tp) end
	-- 发动时检查自己怪兽区域是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只满足spfilter条件的可取对象怪兽
		and Duel.IsExistingTarget(c11234702.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向发动玩家提示“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 取对象选择自己墓地1只满足spfilter条件的怪兽
	local g=Duel.SelectTarget(tp,c11234702.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置连锁操作信息：预计特殊召唤所取对象的1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果处理函数：使用SpecialSummonStep分步特召对象怪兽，并在召唤成功时附加两个无效化效果后完成特召
function c11234702.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时取对象的目标怪兽
	local tc=Duel.GetFirstTarget()
	-- 若目标仍与效果有联系，则尝试以表侧表示分步特殊召唤到自己场上
	if tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		-- 附加效果无效化（EFFECT_DISABLE）：这个效果特殊召唤的怪兽的效果无效化（离场或变里侧时重置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 附加效果无效化（EFFECT_DISABLE_EFFECT）：针对该怪兽已发动的效果也予以无效化（离场或变里侧时重置）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
	-- 配合SpecialSummonStep完成整个特殊召唤结算流程
	Duel.SpecialSummonComplete()
end
-- 定义②效果的调星对象过滤条件：表侧表示、具有等级且属于「科技属」(0x27)字段的怪兽
function c11234702.filter(c)
	return c:IsSetCard(0x27) and c:IsFaceup() and c:GetLevel()>0
end
-- ②效果的target函数：校验对象转移条件并选择自己场上1只满足filter条件的怪兽作为对象
function c11234702.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】对象转移校验if chkc分支漏写了chkc:IsControler(tp)！卡文②明确限定对象为「自己场上」1只「科技属」怪兽，下方IsExistingTarget/SelectTarget也仅搜tp侧(LOCATION_MZONE,0)；但此处未限定控制者，若发生对象转移效果（如转移对象至对方怪兽），chkc会错误判定对方场上的「科技属」怪兽也为合法对象。应改为：if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c11234702.filter(chkc) end
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c11234702.filter(chkc) end
	-- 发动时检查自己怪兽区域是否存在至少1只满足filter条件的可取对象怪兽
	if chk==0 then return Duel.IsExistingTarget(c11234702.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动玩家提示“请选择效果的对象”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 取对象选择自己怪兽区域1只满足filter条件的怪兽
	Duel.SelectTarget(tp,c11234702.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②效果处理函数：若对象有效且表侧表示，让玩家选择等级上升或下降1星并注册到回合结束为止的等级修正效果
function c11234702.lvop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时取对象的目标怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		local sel=0
		local lvl=1
		if tc:IsLevel(1) then
			-- 当目标怪兽等级为1时，只能选择“等级上升1星”选项
			sel=Duel.SelectOption(tp,aux.Stringid(11234702,1))  --"等级上升1星"
		else
			-- 当目标怪兽等级大于1时，让玩家在“等级上升1星”与“等级下降1星”之间选择
			sel=Duel.SelectOption(tp,aux.Stringid(11234702,1),aux.Stringid(11234702,2))  --"等级上升1星/等级下降1星"
		end
		if sel==1 then
			lvl=-1
		end
		-- 那只怪兽的等级直到回合结束时上升或下降1星。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetValue(lvl)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
