--黒薔薇の魔女
-- 效果：
-- 这张卡不能特殊召唤。
-- ①：自己场上没有其他卡存在，这张卡召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是怪兽以外的场合，那张卡送去墓地，这张卡破坏。
function c17720747.initial_effect(c)
	-- 这张卡不能特殊召唤。（不可无效、不可复制的特殊召唤限制效果）
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	-- ①：这张卡召唤的场合，若自己场上没有其他卡存在则发动。自己抽1张，给双方确认。那是怪兽以外的场合，再让那张卡送去墓地，这张卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(17720747,0))  --"抽卡"
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCondition(c17720747.condition)
	e2:SetTarget(c17720747.target)
	e2:SetOperation(c17720747.operation)
	c:RegisterEffect(e2)
end
-- 发动条件函数：检查自己场上的卡总数是否不超过1张（即除本卡自身外没有其他卡存在）。
function c17720747.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 返回自己场上全部卡片数量是否小于等于1（等价于除刚召唤的这张卡外没有其他卡）。
	return Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,0)<=1
end
-- 效果目标函数：必发效果始终可发动，并登记抽1张卡的操作信息。
function c17720747.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置本次连锁的操作信息为己方玩家抽1张卡（因后续送墓与破坏取决于抽到的卡是否为怪兽，发动时不确定，故此处不设置送墓/破坏操作信息）。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果处理函数：预先取得卡组顶的1张卡，执行抽1张卡并给对方确认；若不是怪兽卡则中断效果后将该卡送去墓地并破坏仍与本效果有联系的自身，最后洗切手卡。（注：YGO402 静态诊断提示 e2 的 SetCategory 仅含 CATEGORY_DRAW 未含 CATEGORY_TOGRAVE 与 CATEGORY_DESTROY；因发动时结果不确定，SetOperationInfo 依法不应声明，以防星尘龙等错误连锁，SetCategory 省略属保守合法写法，但确实存在部分依赖 SetCategory 的检测无法识别后续送墓/破坏分类的情况）
function c17720747.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 在抽卡前获取自己卡组最上方的1张卡组成卡片组，以便抽卡后精准引用该卡。
	local g=Duel.GetDecktopGroup(tp,1)
	local tc=g:GetFirst()
	-- 自己从卡组抽1张卡（原因为效果）。
	Duel.Draw(tp,1,REASON_EFFECT)
	if tc then
		-- 将抽到的那张卡展示给对方确认（己方已抽到手卡无需额外提示）。
		Duel.ConfirmCards(1-tp,tc)
		if not tc:IsType(TYPE_MONSTER) then
			-- 中断当前效果处理，使此前的抽卡与随后的送墓、破坏视为不同时处理（符合官方 FAQ 裁定）。
			Duel.BreakEffect()
			-- 将非怪兽的抽到之卡以效果为原因送去墓地。（静态诊断YGO402：e2 的 SetCategory 未包含 CATEGORY_TOGRAVE，属因发动时结果不确定而采用的保守合法省略，但语义分类上未覆盖该分支）
			Duel.SendtoGrave(tc,REASON_EFFECT)
			if e:GetHandler():IsRelateToEffect(e) then
				-- 将仍与本效果有联系的这张卡以效果为原因破坏。（静态诊断YGO402：e2 的 SetCategory 未包含 CATEGORY_DESTROY，属因发动时结果不确定而采用的保守合法省略，防止星尘龙等在发动时误判破坏）
				Duel.Destroy(e:GetHandler(),REASON_EFFECT)
			end
		end
		-- 洗切操作玩家的手卡。
		Duel.ShuffleHand(tp)
	end
end
