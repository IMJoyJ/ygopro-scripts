--先史遺産ウィングス・スフィンクス
-- 效果：
-- 这张卡召唤成功时，可以从自己墓地选择1只名字带有「先史遗产」的5星怪兽特殊召唤。这个效果发动的回合，自己不能把名字带有「先史遗产」的怪兽以外的怪兽特殊召唤。
function c65591858.initial_effect(c)
	-- 这张卡召唤成功时，可以从自己墓地选择1只名字带有「先史遗产」的5星怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(65591858,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCost(c65591858.spcost)
	e1:SetTarget(c65591858.sptg)
	e1:SetOperation(c65591858.spop)
	c:RegisterEffect(e1)
	-- 注册自定义活动计数器(65591858)，监测本回合己方是否特殊召唤过「先史遗产」以外的怪兽；【提示/YGO346】counterfilter 仅校验 c:IsSetCard(0x70) 未校验 c:IsFaceup()，若存在里侧特殊召唤「先史遗产」怪兽的情况，按里侧不具备公开字段的规则口径建议补充 IsFaceup() 判定
	Duel.AddCustomActivityCounter(65591858,ACTIVITY_SPSUMMON,c65591858.counterfilter)
end
-- 计数器过滤函数：返回true表示该特召怪兽属于「先史遗产」(0x70)字段（不计入违规特召）
function c65591858.counterfilter(c)
	return c:IsSetCard(0x70)
end
-- 发动代价函数：检查本回合此前是否未特殊召唤过「先史遗产」以外的怪兽，并施加直到回合结束的特殊召唤自肃
function c65591858.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前条件校验：确认本回合此前己方未进行过「先史遗产」以外的怪兽的特殊召唤
	if chk==0 then return Duel.GetCustomActivityCount(65591858,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这个效果发动的回合，自己不能把名字带有「先史遗产」的怪兽以外的怪兽特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c65591858.splimit)
	-- 向己方注册直到回合结束时生效的誓约型限制效果e1，禁止特殊召唤「先史遗产」以外的怪兽
	Duel.RegisterEffect(e1,tp)
end
-- 特召限制判定函数：拒绝特殊召唤字段不是「先史遗产」(0x70)的怪兽
function c65591858.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsSetCard(0x70)
end
-- 过滤函数：筛选墓地中等级为5、字段为「先史遗产」(0x70)且可被此效果特殊召唤的怪兽
function c65591858.filter(c,e,tp)
	return c:IsLevel(5) and c:IsSetCard(0x70) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果对象与发动校验函数：检测墓地是否存在可取对象的5星「先史遗产」怪兽及场上是否有可用怪兽格
function c65591858.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c65591858.filter(chkc,e,tp) end
	-- 确认己方主要怪兽区域有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认己方墓地存在至少1只符合条件且可成为对象的怪兽
		and Duel.IsExistingTarget(c65591858.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从己方墓地选择1只满足条件的5星「先史遗产」怪兽作为对象
	local g=Duel.SelectTarget(tp,c65591858.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置连锁操作信息：声明本效果将特殊召唤选中的墓地怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果处理函数：获取目标怪兽，若仍与本效果相关联则在己方场上表侧表示特殊召唤
function c65591858.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁选中的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标怪兽以表侧表示特殊召唤到己方场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
